<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
	
	<%@ include file="/WEB-INF/views/common/menubar.jsp" %>
	<div class="content">
		<div class="innerOuter" style="padding: 5% 10%;">
		
		<h1>개인 채팅 서버</h1>
		<button onclick="connect();">접속</button>
		<button onclick="disconnect();">종료</button>
		
		<hr>
		
		<div style="display:flex">
			<div>
				<input type="text" id="chat">
				<button onclick="send();">전송</button>
			</div>
			<div>
				<ul id="userList">
					
				</ul>
			</div>
		</div>
		
			<div id="chatArea">
			
			
			</div>
			<div id="other">
				귓속말 선택된 대상 :
			</div>
		
	
		</div>
		
		
	</div>
	
	<script>
		//접속,종료,전송 함수 정의하여 처리해보기 메시지를 받으면 chatArea에 출력하시오 
		
		let socket;
		
		//귓속말할 대상 아이디 기록용 변수
		let otherId;
		
		//li요소가 클릭되면 해당 아이디 추출 및 기록 이벤트 핸들러
		$("#userList").on("click","li",function(){
			
			let id = $(this).text();
			
			let myId = '${loginMember.userId}';
			
			if(id!=myId){
				$("#other").text("귓속말 선택된 대상: "+id);
				
				otherId = id; //전역변수에 대입시키기
			}else{
				alert('나한테 귓속말은 못해');
			}
			
			console.log(otherId); 
			
		});
		
		//귓속말 선택된 대상이 적힌 영역을 클릭했을때 귓속말 해제시키기 
		$("#other").click(function(){
			
			$(this).text("");//영역 비우기 
			//변수에 담긴 상대아이디 지워주기 
			otherId = null; 
			
			console.log(otherId);
			
		});
		
		
		
		function connect(){
			
			//let url = "ws://localhost:8080/spring/group";
			let url = "ws://192.168.30.22:8080/spring/chat";
			
			if(!socket){//소켓없을때만 처리 
				socket = new WebSocket(url);
			}
			
			//연결이 되었을때
			socket.onopen = function(){
				console.log("연결 처리");
			}
			
			//메시지 받았을때 
			socket.onmessage = function(message){
	
				
				console.log(JSON.parse(message.data));
				
				//전달 데이터 JSON객체 
				let msgJson = JSON.parse(message.data);
				
				//유저 목록
				let userList = msgJson.userList;
				
				if(userList){//접속자 목록이 왔으면
					$("#userList").html("");//비워주기
					
					for(let user of userList){
						$("#userList").append($("<li>").text(user));
					}
				}else{//목록이 아니라면 일반적인 메시지
					
					let div = document.querySelector("#chatArea"); 
					
					//메시지 데이터
					console.log("-------------");
					console.log(msgJson);
					//msgJson을 이용하여 메시지 형태 만들어 출력하기 
					//[시간]텍스트내용 - 아이디 
					
					let str = "["+msgJson.time+"] "+msgJson.message+" - "+msgJson.myId;
					
					$(div).append($("<div>").text(str));
					
				}
				
			}
			
			//연결 종료 되었을때
			socket.onclose = function(){
				let msg = document.createElement("h3");
				msg.textContent = "접속종료";
				
				document.querySelector("#chatArea").append(msg);	
			}
			
			//에러 발생시
			socket.onerror = function(e){
				console.log(e);
			}
		}
		
		function send(){
			
			let input = document.querySelector("#chat");
			//JSON.stringify(객체); 를 이용하여 처리하기 
			
			let obj = {
				message : input.value, //전달 메시지
				myId : '${loginMember.userId}', //내 아이디 
				otherId : otherId, //상대방아이디(귓속말일 경우)
				type : !otherId?1:2 //채팅타입
			};
			
			console.log(obj);
			
			
			
			socket.send(JSON.stringify(obj));
			
			input.value="";//값 지우기
			
			
		}
		
		function disconnect(){
			socket.close();
		}
		
		
		
	</script>
	
	
</body>
</html>