package com.kh.spring.board.controller;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;

import com.kh.spring.board.model.service.BoardService;
import com.kh.spring.board.model.vo.Attachment;
import com.kh.spring.board.model.vo.Board;
import com.kh.spring.board.model.vo.Reply;
import com.kh.spring.common.model.vo.PageInfo;
import com.kh.spring.common.scheduler.template.TaskTest;
import com.kh.spring.common.template.Pagination;

@Controller
public class BoardController {
	
	
	@Autowired
	private BoardService service;
	
	//TaskTest 사용자 정의 스케쥴러가 등록된 클래스 준비
	@Autowired
	private TaskTest taskTest;
	
	
	@RequestMapping("/list.bo")
	public String boardList(@RequestParam(value="page",defaultValue = "1")
						 	int currentPage
						   ,Model model) {
		//게시글 목록 
		//페이징처리에 필요한 요소들 
		//현재페이지값 : currentPage
		//게시글 총 개수 조회해오기 
		int listCount = service.listCount();
		int boardLimit = 5; //게시글 보여줄 개수
		int pageLimit = 10; //페이징바 개수
		
		
		//PageInfo 받아오기 
		PageInfo pi = Pagination.getPageInfo(listCount, currentPage, boardLimit, pageLimit);
		
		ArrayList<Board> list = service.boardList(pi);
		
		//스케쥴러 불러오기 
		//taskTest.taskTest();
		//taskTest.scTrigger();
		//taskTest.scCustomTrigger();
		
		//위임할때 데이터 담아서 전달하기
		model.addAttribute("pi",pi);
		model.addAttribute("list",list);
		
		return "board/boardListView";
	}
	
	
	@RequestMapping("/detail.bo")
	public String boardDetail(int bno
							 ,HttpSession session
							 ,HttpServletRequest request
							 ,Model model) {
		
		//조회수 증가처리 
		int result = service.increaseCount(bno);
		
		if(result>0) { //조회수 증가 성공
			//게시글 조회
			Board b = service.boardDetail(bno);
			
			//스케쥴러 동작시키기
			taskTest.updateStatusN(bno);
			
			model.addAttribute("b",b); //게시글 정보 담아주기 (위임)
			
			return "board/boardDetailView";
		}else{ //조회수 증가 실패 
			session.setAttribute("alertMsg", "게시글 조회 실패");

			return "redirect:"+request.getHeader("referer");//이전 경로로
		}
	}
	
	//글작성 페이지로 이동 메소드
	//@RequestMapping(value = "/insert.bo",method = RequestMethod.GET)
	@GetMapping("/insert.bo")
	public String boardEnroll() {
		
		return "board/boardEnrollForm";
	}
	
	//글작성 요청 
	//@RequestMapping("/insert.bo")
	@PostMapping("/insert.bo")
	public String boardInsert(Board b
							 ,MultipartFile uploadFile
							 ,HttpSession session) {
		/*
		 * 첨부파일 처리를 하려면 form 요청 인코딩 방식이 multipart/form-data로 설정되어야한다.
		 * 이때 기존 요청과는 형식이 달라졌기 때문에 그에 맞는 데이터 형식을 사용해야하는데
		 * multipart 요청을 처리하기 위해선 MultipartResolver가 필요하다.
		 * formdata 형식을 파싱해서 MultipartFile 형태로 처리해주는 도구
		 * 
		 * pom.xml에 commons-fileupload 와 commons-io 두 dependency를 추가한 뒤 
		 * 업로드 처리를 위한 MultipartResolver를 servlet-context에 등록한다.
		 * */
		
		//첨부파일이 전달 되었는지 확인하고 
		//전달된 파일이 있으면 서버에 업로드 처리 및 데이터베이스에 등록할 데이터 처리하기 
		//전달된 파일이 없어도 게시글 정보는 등록되어야하니 해당 부분 조건 처리하기 
		
		//첨부파일이 전달되었는지 확인하는 방법 : MultipartFile 객체에서 파일명 추출해보기
		//첨부파일이 전달되지 않아도 MultipartFile 객체는 주입되기 때문에 null값 비교가 아닌 
		//전달된 파일명이 있는지 확인해보는것
		//파일명 추출 메소드 : getOriginalFileName()
		//전달된 파일명이 비어있지 않은 경우(파일이 있는 경우 처리)
		if(!uploadFile.getOriginalFilename().equals("")) {
			//파일 저장 처리 및 데이터베이스에 등록할 원본 파일명과 변경된 파일명 처리하기
			
			//저장 경로 설정 및 파일명 변경작업 수행(메소드 만들어준것으로 사용)
			String changeName = saveFile(session,uploadFile);
			
			//Board객체에 변경이름이랑 원본이름 넣어주기 
			b.setOriginName(uploadFile.getOriginalFilename());
			b.setChangeName("/resources/uploadFiles/"+changeName);
			
		}
		
		//게시글 등록처리
		int result = service.boardInsert(b);
		
		if(result>0) {
			session.setAttribute("alertMsg", "게시글 등록성공!");
		}else {
			session.setAttribute("alertMsg", "게시글 등록실패!");
		}
		return "redirect:list.bo";
	}
	
	
	//파일 업로드시 처리할 메소드 
	public String saveFile(HttpSession session,MultipartFile uploadFile) {
		//1.원본 파일명 추출
		String originName = uploadFile.getOriginalFilename();
		
		//2.시간형식 문자열로 뽑아주기 
		String currentTime = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
		
		//3.랜덤값 5자리 추출
		int ranNum = (int)(Math.random()*90000+10000);
		
		
		//4.원본파일에서 확장자 추출 (마지막 . 기준으로 잘라내기)
		String ext = originName.substring(originName.lastIndexOf("."));
		
		//5.합쳐주기 
		String changeName = currentTime+ranNum+ext;
		
		//6.서버에 업로드 처리경로 
		//파일 저장 경로는 webapp에 처리해야하는데 이때 이 경로를 찾아올 수 있는 메소드 확인해보기
		//webapp에 resources/uploadFiles 폴더로 경로 잡기 
		String savePath = session.getServletContext().getRealPath("/resources/uploadFiles/");
		
		//7.서버에 업로드 처리 
		//MultipartFile의 transferto 메소드 사용
		try {
			uploadFile.transferTo(new File(savePath+changeName));
		} catch (IOException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
		
		//8.변경된 이름 반환하기
		return changeName;
		
	}
	
	
	@PostMapping("/update.bo")
	public String boardUpdate(int bno,Model model) {
		
		Board b = service.boardDetail(bno); //게시글 상세조회
		
		//게시글 수정하기위해서 게시글 정보 조회하여 모델에 담기
		model.addAttribute("b",b);
		
		return "board/boardUpdateForm";
	}
	
	
	@PostMapping("/boardUpdate.bo")
	public String updateBoard(Board b
							 ,MultipartFile uploadFile
							 ,HttpSession session) {
		/*
		 * 정보수정 성공시 성공메시지와 함께 새로운 첨부파일이 있고 기존에 첨부파일이 있었다면 해당 파일 삭제 후 디테일뷰로 재요청
		 * 정보수정 실패시 실패 메시지와 함께 디테일뷰로 재요청
		 * 
		 * 새로운 첨부파일이 있는 경우 - 데이터베이스에 변경된 데이터 적용 + 서버에 업로드된 기존 첨부파일 삭제 
		 * 새로운 첨부파일이 없는 경우 - 데이터베이스에 변경된 데이터 적용 
		 * 게시글 등록 기능에서 사용했던 첨부파일 처리 참고해서 진행할것
		 * 
		 * 첨부파일 삭제하는 방법 - 실제 파일저장경로찾아서 해당 파일을 파일객체에 연결하여 .delete() 메소드 사용
		 * */
		
		String deleteFile = null;
		//새로운 첨부파일이 전달되었는지 확인하기 
		if(!uploadFile.getOriginalFilename().equals("")) {
			
			//기존 첨부파일이 있는지 없는지 확인 (만약 새 첨부파일이 있고 기존 첨부파일도 있었으면 기존첨부파일을 지워야한다.)
			if(b.getOriginName()!=null) { 
				deleteFile = b.getChangeName();//서버에 저장된 경로(변경된 파일명) 추후 삭제처리용
			}
			
			//새로 업로드된 파일 서버에 업로드 및 변경이름 받아오기 
			String changeName = saveFile(session,uploadFile);
			
			//업로드 되었다면 데이터베이스에 등록할 이름들 board객체에 넣어주기 
			b.setOriginName(uploadFile.getOriginalFilename()); //원본파일명
			b.setChangeName("/resources/uploadFiles/"+changeName);//저장경로 담기
		}
			
		int result = service.updateBoard(b);
		
		if(result>0) {//정보수정 성공 
			session.setAttribute("alertMsg", "정보 수정 성공!");
			
			//기존 첨부파일이 있었다면 삭제하기 
			if(deleteFile!=null) {//기존 파일경로가 저장되어있다면
				//파일 객체로 해당 경로 잡아서 삭제처리하기 
				String path = session.getServletContext().getRealPath(deleteFile);
				
				//실제 파일 저장경로로 파일 연결
				new File(path).delete();
			}
			
		}else {//정보수정 실패
			session.setAttribute("alertMsg", "정보 수정 실패!");
		}
		
		return "redirect:/detail.bo?bno="+b.getBoardNo();//기존 상세페이지로 이동
	}
	
	@PostMapping("/delete.bo")
	public String deleteBoard(int bno,String filePath,HttpSession session) {
	
		//게시글 삭제 요청 
		int result = service.deleteBoard(bno);
		
		
		if(result>0) {//데이터베이스에서 삭제처리 성공
			
			//전달받은 파일 경로로 해당 파일 삭제하기 
			session.setAttribute("alertMsg", "게시글이 삭제되었습니다.");
			
			//파일삭제 
			new File(session.getServletContext().getRealPath(filePath)).delete();
			
			return "redirect:/list.bo";//게시글이 삭제되었으니 목록으로 보내기
			
		}else {//실패 
			session.setAttribute("alertMsg", "게시글 삭제 실패");
			
			return "redirect:/detail.bo?bno="+bno; //원래 페이지
		}
		
	}
	
	
	//검색 메소드
	@RequestMapping("/search.bo")
	public String searchList(@RequestParam(value="page",defaultValue = "1")
							 int currentPage
							,String condition
							,String keyword
							,Model model) {
		
		//전달받은 키워드와 카테고리를 map에 담아가기
		//페이징처리에 필요한 데이터 준비해서 PageInfo에 담아주고 페이징 처리하기 
		//searchListCount() - 게시글 개수 조회 
		//기존 작성한 searchList의 매개변수가 변경되어야한다(pi가 추가 전달되어야함)
		//rowbounds 객체 이용해서 페이징 처리후 jsp페이지에도 pi 전달해서 페이징바 만들기
		//검색창에 선택했던 condition과 keyword가 유지 되도록 처리해보기
		HashMap<String,String> map = new HashMap<>();
		map.put("condition", condition);
		map.put("keyword", keyword);
		
		//페이징처리를 위한 데이터들 준비 
		//조건에 맞는 검색 결과 개수를 찾아와야하기 때문에 map 전달 
		int listCount = service.searchListCount(map);
		int boardLimit = 5;
		int pageLimit = 10;
		
		PageInfo pi = Pagination.getPageInfo(listCount, currentPage, boardLimit, pageLimit);
		
		
		ArrayList<Board> searchList = service.searchList(map,pi);
		
		model.addAttribute("list",searchList);
		model.addAttribute("pi",pi);//pageinfo 정보도 전달하기 (페이징바 처리용)
		model.addAttribute("map",map);//검색 정보도 전달하기 (기존 검색 내용 유지용)
		
		
		return "board/boardListView";
	}
	
	
	//댓글 목록 조회
	
	@ResponseBody
	@RequestMapping(value="/selectList.re",produces="application/json;charset=UTF-8")
	public List<Reply> replyList(int refBno) {
		
		//참조게시글 번호를 이용하여 해당 게시글에 작성된 댓글 목록 조회해오기
		
		List<Reply> list = service.replyList(refBno);
		
		//목록 반환 
		return list;
	}
	
	
	@ResponseBody
	@RequestMapping("/insertReply.re")
	public int insertReply(Reply r) {
		
		int result = service.insertReply(r);
		
		//반환값 보내기(프론트에서 성공실패 처리)
		return result;
	}
	
	
	@ResponseBody
	@RequestMapping("/topList.bo")
	public List<Board> topList(){
		
		List<Board> list = service.topList();
		
		return list;
	}
	
	
	//사진게시글 목록 
	@RequestMapping("/photoList.ph")
	public String photoList(Model model) {
		
		//사진게시글 목록 조회하기 
		//조회하는 첨부파일은 대표이미지만 조회하기
		List<Board> list = service.photoList();
		
		model.addAttribute("list",list);
		
		return "photo/photoList";
		
	}
	
	
	//사진게시글 작성 영역으로
	@RequestMapping("/insert.ph")
	public String photoEnrollForm() {
		
		return "photo/photoEnrollForm";
	}
	
	
	//사진게시글 작성 
	@PostMapping("/insert.ph")
	//public String photoInsert(Board b,MultipartFile[] uploadFiles) { //첨부파일 여러개 배열로 받기 
	public String photoInsert(Board b
							 ,ArrayList<MultipartFile> uploadFiles
							 ,HttpSession session) {//list로 받아주기
		//첨부파일이 여러개일땐 해당 name값을 이용해서 MultipartFile의 배열 또는 리스트(제네릭)형태로 전달 받는다.
		//첨부파일 정보들이 여러개인 경우 각 첨부파일 정보를 구분지어 데이터베이스에 등록하여야한다.
		//해당 데이터들 추출하여 VO에 담아주기 
		ArrayList<Attachment> atList = new ArrayList<>();
		
		int count = 1; //첨부파일 대표사진 확인용 
		
		//반복문을 이용하여 전달받은 첨부파일들 처리하기 
		for(MultipartFile file : uploadFiles) {
			String changeName = saveFile(session, file);//파일 업로드 및 서버업로드파일명 받기
			String originName = file.getOriginalFilename();//원본파일명 추출 
			
			//파일 정보 객체 생성해서 리스트에 추가해주기 
			Attachment at = new Attachment();
			at.setChangeName(changeName);
			at.setOriginName(originName);
			at.setFilePath("/resources/uploadFiles/"); //저장경로작성
			//참조게시글 번호 추가는 아직 게시글이 등록되지 않았기 때문에 
			//게시글이 먼저 등록된 이후에 번호를 가져와야한다.
			
			
			if(count==1) {
				at.setFileLevel(count++); //1번 대표사진 판별용 데이터 추가 
			}else {
				at.setFileLevel(2); //대표사진 제외 나머지 사진들 2번 
			}
			
			//리스트에 추가
			atList.add(at);
		}
		
		//게시글 등록처리 
		//서비스에 게시글정보 Board와 첨부파일 목록 정보 List를 전달하기 
		int result = service.insertPhoto(b,atList);
		
		//등록 성공
		if(result>0) {
			session.setAttribute("alertMsg", "사진게시글 등록 성공!");
		}else {
			session.setAttribute("alertMsg", "사진게시글 등록 실패!");
		}
		
		
		return "redirect:/photoList.ph";
	}
	
	//사진게시글 상세보기
	@RequestMapping("/detail.ph")
	public String photoDetail(int bno
						     ,Model model) {
		
		//게시글 정보와 첨부파일 목록 조회하기
		Board b = service.boardDetail(bno);
		
		//첨부파일 목록 조회해오기 (참조 게시글 번호 전달하여 첨부파일 목록 조회하기
		List<Attachment> atList = service.AttachmentList(bno);
		
		
		model.addAttribute("b",b);
		model.addAttribute("atList",atList);
		
		
		return "photo/photoDetail";
	}
	

	
	
	
	
	
}
