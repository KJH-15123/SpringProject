<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Document</title>
</head>
<body>
	<!-- 정적방식 include -->
    <%@include file="menubar.jsp" %>

    <br>
    <div align="center">
        <img src="https://cdn2.iconfinder.com/data/icons/oops-404-error/64/208_balloon-bubble-chat-conversation-sorry-speech-256.png">
        <br><br>
        <h1 style="font-weight:bold;">${errorMsg} </h1>
        <br>
        <h3><a href="${contextRoot}">메인으로 돌아가기</a></h3>
        
        <c:remove var="errorMsg"/>
    </div>
    <br>
	<!-- 동적방식 include -->
    <jsp:include page="footer.jsp" />
    
</body>
</html>