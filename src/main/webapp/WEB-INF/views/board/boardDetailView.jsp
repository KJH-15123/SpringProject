<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Document</title>
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.4.1/jquery.min.js"></script>
    <link rel="stylesheet" href="https://maxcdn.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
    <script src="https://maxcdn.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
    <style>
        .content {
            background-color:rgb(247, 245, 245);
            width:80%;
            margin:auto;
        }
        .innerOuter {
            border:1px solid lightgray;
            width:80%;
            margin:auto;
            padding:5% 10%;
            background-color:white;
        }

        table * {margin:5px;}
        table {width:100%;}
    </style>
</head>
<body>
        
    <%@ include file = "/WEB-INF/views/common/menubar.jsp" %>

    <div class="content">
        <br><br>
        <div class="innerOuter">
            <h2>게시글 상세보기</h2>
            <br>

            <a class="btn btn-secondary" style="float:right;" href="${header.referer }">목록으로</a>
            <br><br>
			
			
	            <table id="contentArea" algin="center" class="table">
	                <tr>
	                    <th width="100">제목</th>
	                    <td colspan="3">${b.boardTitle }</td>
	                </tr>
	                <tr>
	                    <th>작성자</th>
	                    <td>${b.boardWriter }</td>
	                    <th>작성일</th>
	                    <td>${b.createDate }</td>
	                </tr>
	                <tr>
	                    <th>첨부파일</th>
	                    <td colspan="3">
	                    	<c:choose>
	                    		<c:when test="${empty b.originName }">
	                    			첨부파일이 없습니다.
	                    		</c:when>
	                    		<c:otherwise>
			                        <a href="${contextRoot}${b.changeName}" download="${b.originName }">${b.originName }</a>
	                    		</c:otherwise>
	                    	</c:choose>
	                    </td>
	                </tr>
	                <tr>
	                    <th>내용</th>
	                    <td colspan="3"></td>
	                </tr>
	                <tr>
	                    <td colspan="4"><p style="height:150px;">${b.boardContent }</p></td>
	                </tr>
	            </table>
	            <br>
	            
	            
	            <div align="center">
	                <!-- 수정하기, 삭제하기 버튼은 이 글이 본인이 작성한 글일 경우에만 보여져야 함 
	                	 boardUpdate()
	                	 update.bo 
	                	 boardUpdateForm.jsp
	                -->
	                <c:if test="${loginMember.userId eq b.boardWriter}">
	                
<!-- 						<form action="update.bo" method="post"> -->
<%-- 							<input type="hidden" name="bno" value="${b.boardNo }">  --%>
		                	<button type="button" id='updateBtn' class="btn btn-primary">수정하기</button>
<!-- 			            </form> -->
			            
<!-- 						<form action="delete.bo" method="post"> -->
		                	<button type="button" id="deleteBtn" class="btn btn-danger">삭제하기</button>
<!-- 		                </form> -->
	                </c:if>
	            </div>
            
            <script>
            
            	$(function(){
            		//댓글목록 조회 함수 호출
            		replyList();
            		
            		
            		//수정하기 또는 삭제하기 버튼 눌렀을때 url로 데이터 접근 및 요청이 불가능하도록 
            		//post방식으로 submit하기 스크립트 구문 작성
            		
            		$("#updateBtn").click(function(){
            			//form태그 및 전달데이터 태그 작성하여 body영역에(문서) 추가하고 실행시키기(submit)
            			
            			//form에는 action과 method 추가 (서버에 요청용 form) 
            			let form = $("<form>").attr("action","update.bo").attr("method","post"); 
            			//type,name,value 추가 (글번호 전달용 input)
            			let input = $("<input>").attr("type","hidden").attr("name","bno").attr("value","${b.boardNo}");
            			
            			//form태그에 input태그 넣기
            			form.append(input);
            			
						//form태그를 body태그영역에 추가하여 submit() 요청하기  			
            			$("body").append(form);
						
						//서버에 submit 요청하기
						form.submit();
            		});
            		
            		
            		/*	
            			삭제하기 버튼 눌렀을때 이벤트 동작으로 처리하기 
            			confirm 을 이용하여 확인을 누르면 동작 처리
            			게시글 삭제 요청 매핑 : delete.bo
            			게시글 삭제 메소드 : deleteBoard() 
            			db데이터를 삭제 한 이후에 해당 게시글에 첨부파일이 있다면 해당 첨부파일도 삭제하기
            		*/
						
            		$("#deleteBtn").click(function(){
            			
            			let flag = confirm("정말 삭제하시겠습니까?");
            			
            			if(flag){
            				let form = $("<form>").attr("action","delete.bo").attr("method","post");
            				let bnoInput = $("<input>").attr("type","hidden")
            										   .attr("name","bno")
            										   .attr("value","${b.boardNo}");
            				
            				let filePath = $("<input>").attr("type","hidden")
            										   .attr("name","filePath")
            										   .attr("value","${b.changeName}");
            				
            				//form에 input 요소 추가하고 body에 추가하여 submit처리하기
            				form.append(bnoInput,filePath);
            				
            				$("body").append(form);
            				
            				form.submit();
            			}
            		});
            	});
            	
            	
            	/*
            		매핑 주소 및 메소드명 : replyList / selectList.re
            		해당 상세페이지 들어오면 비동기요청 처리되어 댓글 목록 불러오기 
            		댓글 개수도 추가 (rcount 위치)
            		
            		model은 VO 제외 board꺼 사용하기 mapper도 마찬가지
            		
            	*/
            	
            	function replyList(){
            			
            		$.ajax({
            			url : "selectList.re",
            			data : {
            				//어떤 게시글에 달린 댓글인지 알아야하기 때문에 참조 게시글 번호 전달
            				refBno : ${b.boardNo}
            			},
            			success : function(list){
            				
            				$("#replyArea tbody").html("");//비워놓기
            				for(let r of list){
            					let tr = $("<tr>");
            					tr.append($("<td>").text(r.replyWriter)
            							 ,$("<td>").text(r.replyContent)
            							 ,$("<td>").text(r.createDate));
            					
            					$("#replyArea tbody").append(tr);
            				}
            				$("#rcount").text(list.length); //댓글개수 넣어주기
            			},
            			error : function(){
            				console.log("통신 오류");
            			}
            		});
            	}
            	
            	/*
            		댓글 등록하기 버튼 누르면 해당 댓글내용 등록처리하기 
            		insertReply.re  매핑명 
            		insertReply() 메소드명
            		등록 후 목록이 갱신될 수 있도록 처리하기 
            		댓글 등록은 로그인된 상태에서만 가능하도록 처리할것
            		
            		성공 실패 여부는 alert 메시지로 처리 (댓글 등록 성공! / 댓글 등록 실패!)
            	*/
            	
            	$(function(){
            		
            		$("#replyBtn").click(function(){
            			
            			$.ajax({
            				url : "insertReply.re",
            				data : {
            					replyContent : $("#content").val(),
            					refBno : ${b.boardNo},
            					replyWriter : "${loginMember.userId}"
            					//el로 뽑은 문자열은 자바스크립트에서 값 자체로 출력되기 때문에
            					//문자열이라면 " "로 문자열 처리를 해야한다. 
            				},
            				success : function(result){
            						
            					if(result>0){
            						alert("댓글등록 성공!");
            						replyList();
            						$("#content").val(""); //입력값 지우기 
            					}else{
            						alert("댓글등록 실패!");
            					}
            				},
            				error : function(){
            					console.log("통신 오류");
            				}
            				
            			});
            		
            		});
            		
            	});
            	
            	
            </script>
            
            <br><br>

            <!-- 댓글 기능은 나중에 ajax 배우고 나서 구현할 예정! 우선은 화면구현만 해놓음 -->
            <table id="replyArea" class="table" align="center">
                <thead>
                    <tr>
                        <th colspan="2">
                        	<c:choose>
                        		<c:when test="${empty loginMember }">
		                            <textarea class="form-control" placeholder="로그인 후 이용가능합니다." id="content" cols="55" rows="2" style="resize:none; width:100%;" readonly></textarea>
                        		</c:when>
                        		<c:otherwise>
                        			    <textarea class="form-control" id="content" cols="55" rows="2" style="resize:none; width:100%;"></textarea>
                        		</c:otherwise>
                        	</c:choose>
                        </th>
                        <th style="vertical-align:middle"><button id="replyBtn" class="btn btn-secondary">등록하기</button></th>
                    </tr>
                    <tr>
                        <td colspan="3">댓글(<span id="rcount"></span>)</td>
                    </tr>
                </thead>
                <tbody>
<!--                     <tr> -->
<!--                         <th>user02</th> -->
<!--                         <td>ㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋ꿀잼</td> -->
<!--                         <td>2020-03-12</td> -->
<!--                     </tr> -->
                   
                </tbody>
            </table>
        </div>
        <br><br>

    </div>
    
    <jsp:include page="/WEB-INF/views/common/footer.jsp" />
    
</body>
</html>