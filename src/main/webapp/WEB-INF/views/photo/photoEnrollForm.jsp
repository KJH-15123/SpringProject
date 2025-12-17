<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>사진 게시판 작성</title>
<script
	src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
<link rel="stylesheet"
	href="https://maxcdn.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
<script
	src="https://maxcdn.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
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

#enrollForm table {
	width: 100%;
}

#enrollForm table * {
	margin: 5px;
}

.preview img {
	width: 150px;
	height: 120px;
	object-fit: cover;
	margin: 5px;
	border: 1px solid #ccc;
}
</style>
</head>
<body>

	<%@ include file="/WEB-INF/views/common/menubar.jsp"%>

	<div class="content">
		<br> <br>
		<div class="innerOuter">
			<h2>사진 게시글 작성</h2>
			<br>

			<form id="enrollForm" method="post" action="${contextRoot}/insert.ph"
				enctype="multipart/form-data">
				<input type="hidden" name="boardWriter" value="${loginMember.userId }" />
				
				<table class="table">
					<tr>
						<th><label for="boardTitle">제목</label></th>
						<td><input type="text" id="boardTitle" class="form-control"
							name="boardTitle" required></td>
					</tr>
					<tr>
						<th><label for="boardContent">내용</label></th>
						<td><textarea id="boardContent" class="form-control" rows="5"
								name="boardContent" required></textarea></td>
					</tr>
				</table>

				<div class="form-group">
					<label>대표 이미지 (필수)</label> 
					<button type="button" id="addImg">이미지추가</button>
					<input type="file" id="thumbnail" name="uploadFiles"
						class="form-control-file" accept="image/*" required multiple>
				</div>
				<div id="fileName-area"></div>
				<div class="preview d-flex flex-wrap" id="preview-area"></div>

				<div class="text-center">
					<button type="submit" class="btn btn-primary">등록하기</button>
					<button type="reset" class="btn btn-danger">취소하기</button>
				</div>
			</form>
		</div>
		<br> <br>
	</div>

	<jsp:include page="/WEB-INF/views/common/footer.jsp" />
	
		
	
	
	
	
	