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
			
			<h1>개인 채팅 가능 서버</h1>
			<button onclick="connect();">접속</button>
			<button onclick="disconnect();">종료</button>
			
			<hr>
			
			
			<input type="text" id="chat">
			<button onclick="send();">전송</button>
			
			<!-- 상대방 아이디  -->
			<span id="otherId">user01</span>
			
			<div id="chatArea"></div>
	
		</div>
	</div>
	
	
	<script>
		//접속,종료,전송 함수 정의하여 처리해보기 메시지를 받으면 chatArea에 출력하시오 
		
		let socket;
		
		function connect(){
			
			//192.168.30.22
			let url = "ws://192.168.30.22:8080/spring/private";
			
			if(!socket){//소켓없을때만 처리 
				socket = new WebSocket(url);
			}
			
			//연결이 되었을때
			socket.onopen = function(){
				console.log("연결 처리");
			}
			
			//메시지 받았을때 
			socket.onmessage = function(message){
				//전달받은 mesaage.data 는 문자열형태로 되어있는 json 문자열이다.
				//json문자열을 json 객체로 변환하는 작업이 필요
				//JSON.stringify(객체); - json 객체를 문자열로 변환해주는 함수 
				//JSON.parse(문자열); - json객체 문자열을 json객체로 변환해주는 함수 
				
				console.log(message.data);
				console.log(JSON.parse(message.data));
				
				let msg = JSON.parse(message.data);
				
				
				let div = document.querySelector("#chatArea"); 
				
				//메시지 데이터
				let newDiv = document.createElement("div");
				newDiv.textContent = msg.myId+"["+msg.message+"]";
				
				div.append(newDiv); //텍스트 담은 div 넣어주기
				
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
			//JSON.stringify(객체); - json 객체를 문자열로 변환해주는 함수 
			//여러 데이터를 메시지로 전송하기 위해서 객체 만들고 전달하기 
			
			//입력 요소 추출
			let input = document.querySelector("#chat");
			//상대방 아이디 추출
			let otherId = document.querySelector("#otherId").innerText;
			
			//전달하고자 하는 데이터들을 JSON 객체로 만들어 전달해보기 
			let obj = {
				msg : input.value, //입력값
				userId : '${loginMember.userId}', //내 아이디
				otherId : otherId, //상대방 아이디
				type : 2
			};
			
			//위에서 만든 데이터 객체 전달해보기
			//obj그냥 전달하면 tostring 처리되어 [object Object] 텍스트만 전달됨
			//따라서 json 객체문자열 형태로 전달하여 서버에서 파싱할 수 있도록 처리하기
			socket.send(JSON.stringify(obj));
			
			input.value="";//값 지우기
			
			
		}
		
		function disconnect(){
			socket.close();
		}
		
		
		
	</script>
	
	
</body>
</html>