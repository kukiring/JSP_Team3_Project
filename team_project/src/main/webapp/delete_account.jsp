<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.time.*" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="javafile.Report" %>
<!-- api키나 오라클 유저 비밀번호 부분 따로 관리 -->
<%@ include file="./config.jsp" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원탈퇴</title>
<!-- 스타일태그 분리 main.css, login.css-->
<link rel="stylesheet" href="${pageContext.request.contextPath}/stylefile/main.css"> 
<link rel="stylesheet" href="${pageContext.request.contextPath}/stylefile/login.css"> 
<style>
.delete_account_form
{
	display: flex; /* 자식을 졍렬시키는 스타일 */
	justify-content: center; /* 자식을 가로 중앙 정렬 */
   	align-items: center;     /* 자식을 세로 중앙 정렬 */	
	flex-direction : column;

	margin-bottom : 5px;	
	
	background-color : #FFFFFF;
}
#delete_account_button
{
	background-color : #036AA2;
	width : 400px;
	height : 80px;
	
	margin-top :15px;
	margin-bottom :5px;
	
	font-size : 15px;
	font-weight: bold;
}
#not_delete_account_button
{
	background-color : #FCFCFF;
	width : 400px;
	height : 80px;
	
	margin-top :5px;
	margin-bottom :50px;
	
	font-size : 15px;
	font-weight: bold;
}
</style>
</head>
<body>
	<%
        /** 로그아웃 상태일 경우 튕겨내기 */
	    Object loginName = session.getAttribute("name");
		
	    if(loginName == null)
	    {
	    	out.print("<script>alert('로그아웃 상태입니다.');");
			out.print("location.href = './home_page.jsp';");		
			out.print("</script>");
	    }  
	%>
<div class="page">
    <%@ include file="/header.jsp" %>
    <div class="main">
        <div class="login">
        	<div class="login_form_div">
        	<p class="login_title">
        	<b>회원탈퇴</b>
        	</p>
        	<p style="color : red;">정말 계정을 삭제하시겠습니까?</p>
	        	<form class="delete_account_form"action = delete_account_process.jsp method = "POST">
	        	<p>
	        	<input type = "submit" id = "delete_account_button" value = "회원 탈퇴" >
	        	</p>
	        	</form>
	        	<form class="delete_account_form"action = home_page.jsp method = "POST">
	        	<p>
	        	<input type = "submit" id = "not_delete_account_button" value = "회원 탈퇴 취소" >
	        	</p>	
	        	</form>
        	</div>
        </div><!-- /div class="login" -->
    </div><!-- /div class="main" -->
</div><!-- /div class="page" -->



</body>
</html>