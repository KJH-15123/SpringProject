<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>사진 게시글 상세보기</title>

<style>
.content {
	background-color: rgb(247, 245, 245);
	width: 80%;
	margin: auto;
}

.innerOuter {
	border: 1px solid lightgray;
	width: 80%;
	margin: auto;
	padding: 5% 10%;
	background-color: white;
}

.preview-img {
	width: 250px;
	height: 170px;
	object-fit: cover;
	cursor: pointer;
	border: 1px solid #ccc;
	margin: 5px;
}
</style>
</head>
<body>

	<%@ include file="/WEB-INF/views/common/menubar.jsp"%>

	<div class="content">
		<br>
		<br>
		<div class="innerOuter">
			<h2 class="text-center">사진 게시글 상세보기</h2>
			<br>

			<table class="table table-bordered text-center">
				<tr>
					<th width="150">제목</th>
					<td colspan="3">${b.boardTitle }</td>
				</tr>
				<tr>
					<th>작성자</th>
					<td>${b.boardWriter }</td>
					<th>작성일</th>
					<td>${b.createDate }</td>
				</tr>
				<tr>
					<th>내용</th>
					<td colspan="3">
						<p style="min-height: 50px">${b.boardContent }</p>
					</td>
				</tr>
				<c:forEach items="${atList }" var="at" varStatus="vs">
					<c:choose>
						<c:when test="${vs.first }"> <!-- 첫번째 요소일때 -->
							<tr>
								<th>대표사진</th>
								<td colspan="3"><img class="preview-img" src="${contextRoot }${at.changeName}" alt="대표 이미지">
								</td>
							</tr>
						</c:when>
						<c:otherwise>
							<tr>
								<th>상세사진</th>
								<td colspan="3"><img class="preview-img" src="${contextRoot }${at.changeName}" alt="상세 이미지">
			
								</td>
							</tr>
						</c:otherwise>	
					</c:choose>
				</c:forEach>
			</table>

			<div class="text-center mt-4">
				<a href="" class="btn btn-primary">수정하기</a>
				<button type="button" class="btn btn-secondary"
					onclick="history.back();">뒤로가기</button>
			</div>
		</div>
		<br>
		<br>
	</div>

	<jsp:include page="/WEB-INF/views/common/footer.jsp" />

</body>
</html>
