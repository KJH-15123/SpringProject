<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
	<%@ include file="/WEB-INF/views/common/menubar.jsp"%>
	<%-- 	<%@include file="common/menubar.jsp" %> --%>

	<!-- 
		게시글 중 조회수가 높은 순으로 상위 5개를 조회하여 목록 뽑아주기 
		매핑주소 topList.bo
		메소드명 topList()
		tbody에 목록화 후 해당 글을 클릭했을때 상세보기 페이지로 이동하기까지 구현해보기.
	
	 -->
	<hr>
		<div align="center">
			<button onclick="location.href='${contextRoot}/websocket/basic'">기본 채팅 서버</button>
			<button onclick="location.href='${contextRoot}/websocket/group'">그룹 채팅 서버</button>
			<button onclick="location.href='${contextRoot}/websocket/member'">멤버 채팅 서버</button>
			<button onclick="location.href='${contextRoot}/websocket/private'">개인 채팅 서버</button>
			<button onclick="location.href='${contextRoot}/websocket/chat'">개인 채팅 서버</button>
		</div>
	<hr>
	 
	 
	<script>
		$(function() {

			$.ajax({
				url : "topList.bo",
				success : function(data) {

					for(let b of data){
						let tr = $("<tr>");
						tr.append($("<td>").text(b.boardNo)
								 ,$("<td>").text(b.boardTitle)
								 ,$("<td>").text(b.boardWriter)
								 ,$("<td>").text(b.count)
								 ,$("<td>").text(b.createDate)
								 ,$("<td>").text(b.originName?'★':''));
// 						if(b.originName){
// 							tr.append($("<td>").text('★'));
// 						}else{
// 							tr.append($("<td>").text(''));
// 						}
						$("#boardList tbody").append(tr);
					}
				},
				error : function() {
					console.log("통신 오류");
				}
			});
			
			//상세보기 페이지로 이동 이벤트
			//$("#boardList tbody tr").click(function(){
			//동적으로 추가된 요소에도 이벤트를 걸고자한다면 
			//상위요소 선택자 -> 하위요소 선택자 이벤트 동작 방식을 이용해야한다.
			$("#boardList").on("click","tbody tr",function(){
				
				//console.log($(this).children().first().text());
				let bno = $(this).children().first().text();
				//상세보기페이지로 이동 
				location.href="detail.bo?bno="+bno;
				
			});
			
			
			
		});
	</script>

	<div class="content">
		<br>
		<br>
		<div class="innerOuter" style="padding: 5% 10%;">
			<h2>TOP 5 게시판</h2>
			<br>

			<table id="boardList" class="table table-hover" align="center">
				<thead>
					<tr>
						<th>글번호</th>
						<th>제목</th>
						<th>작성자</th>
						<th>조회수</th>
						<th>작성일</th>
						<th>첨부파일</th>
					</tr>
				</thead>
				<tbody>

				</tbody>
			</table>
		</div>
	</div>

</body>
</html>