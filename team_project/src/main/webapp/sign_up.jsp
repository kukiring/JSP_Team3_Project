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
<title>회원 가입</title>
<script type="text/javascript">
	/* 각각의 제약조건을 체크하는 함수 */
	function check(regExp, e, msg) {
		if(!regExp.test(e.value))
		{
			alert(msg);	
			e.select();
			return false;
		}
		return true;
	}
	
	/* 유효성 검사 함수 */
	function checkSignUp()
	{
		var regExpId = /^[a-zA-Z][a-zA-Z0-9]{3,19}$/;   // 영문, 숫자만 8~20자, 첫 글자는 무조건 영문
		var regExpPasswd = /^[a-zA-Z0-9]{8,16}$/;   // 영문, 숫자만 8~16자
		var regExpHasAlpha = /[a-zA-Z]/; 			// 영문이 하나라도 있는가
		var regExpHasDigit = /[0-9]/; 				// 숫자가 하나라도 있는가
		var regExpName  = /^[가-힣a-zA-Z]+$/;			// 영문, 한글로 최소 1자, 최대 제한 없음
		
		// 폼 가져오기
		var form = document.sign_up;
		
		if(!check(regExpId, form.id, "영문으로 시작하며 영문, 숫자로 이루어진 8~20자 아이디만 허용됩니다."))
		{
			return false;
		}
		
		if(!check(regExpPasswd, form.passwd, "영문, 숫자로 이루어진 8~16자만 허용됩니다."))
		{
			return false;
		}
		if(!check(regExpHasDigit, form.passwd, "숫자를 1개 이상 포함해야 합니다."))
		{
			return false;
		}
		if(!check(regExpHasAlpha, form.passwd, "영문을 1개 이상 포함해야 합니다."))
		{
			return false;
		}
		
		if(!check(regExpName, form.name, "한글 또는 영어로 이루어진 이름을 입력해 주세요."))
		{
			return false;
		}
		form.submit();
		return true;
	}
</script>
<!-- 스타일태그 분리 main.css, login.css-->
<link rel="stylesheet" href="${pageContext.request.contextPath}/stylefile/main.css"> 
<link rel="stylesheet" href="${pageContext.request.contextPath}/stylefile/sign_up.css"> 
</head>
<body>
	<%
        /** 로그인 상태일 경우 튕겨내기 */
	    Object loginName = session.getAttribute("name");
		
	    if(loginName != null)
	    {
	    	out.print("<script>alert('이미 로그인 상태입니다.');");
			out.print("location.href = './home_page.jsp';");		
			out.print("</script>");
	    }  
	%>
<div class="page">
    <%@ include file="/header.jsp" %>
    <div class="main">
        <div class="sign_up">
        	<div class="sign_up_form_div">
        	<p class="sign_up_title"><b>회원 가입</b></p>
        	<form class="sign_up_form" name = "sign_up" action = sign_up_process.jsp method = "POST"
        	 onsubmit="return checkSignUp()">
	        	<p class = "input_explanation_box_top">*표시가 있는 항목은 필수적으로 입력해야 합니다.</p>
	        	
				<p class = "input_area">
					<span class = "input_text_box">아 이 디* :&nbsp;</span>
					<input type = "text" id = "input_id" name = "id" placeholder = "&nbsp;&nbsp;아이디를 입력하세요">
				</p>
				<p class = "input_explanation_box">영문으로 시작하며 영문, 숫자로 이루어진 8~20자 아이디만 허용됩니다.</p>
				
	        	<p class = "input_area">
	        		<span class = "input_text_box">비밀번호* :&nbsp;</span>
	        		<input type = "password" id = "input_password" name = "passwd" placeholder = "&nbsp;&nbsp;비밀번호를 입력하세요">
	        	</p>
	        	<p class = "input_explanation_box">영문, 숫자로 이루어진 8~16자만 허용됩니다. 또한, 영문과 숫자를 최소 1개씩 포함해야합니다.</p>
	        	
	        	<p class = "input_area">
	        		<span class = "input_text_box">이름* :&nbsp;</span>
					<input type = "text" class = "input_box" name = "name" placeholder = "&nbsp;&nbsp;이름을 입력하세요">
	        	</p>
	        	<p class = "input_explanation_box"></p>
	        	
	        	<p class = "input_area">
	        		<span class = "input_text_box">관리자 코드 :&nbsp;</span>
					<input type = "password" class = "input_box" name = "admin_code" placeholder = "&nbsp;&nbsp;관리자 회원가입일 경우 입력하세요">
	        	</p>
	        	<p class = "input_explanation_box">관리자 회원가입일 경우 관리자 코드를 입력해야 합니다.</p>
	        	
	        	<p><input type = "submit" class = "submit_button" value = "회원 가입" ></p>	
			</form>
        	</div>
        </div><!-- /div class="login" -->
    </div><!-- /div class="main" -->
</div><!-- /div class="page" -->
</body>
</html>