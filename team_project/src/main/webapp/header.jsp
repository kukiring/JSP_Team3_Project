<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<style>
    /* 헤더 스타일 */
    .header {
        height: 60px;
        background-color: #2c3e50;
        color: #fff;
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 0 20px;
        border-bottom: 1px solid #1a252f;
    }
    .header .logo { font-size: 18px; font-weight: bold;}
    .header .logo a {color: #fff;}
    .header .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-size: 14px; }
    .header .nav-links a:hover { color: #3498db; }
</style>
<header class="header">
    <div class="nav-links">
        <a href="./home_page.jsp">지도 보기</a>
        <a href="./report_board.jsp">신고 게시판</a>
        <a href="./write.jsp">쓰레기 신고하기</a>
        <%
        /** 같은 변수명으로 중복 선언을 위해 header로 시작하는 변수명을 사용 */
	    Object headerLoginName = session.getAttribute("name");
        Object headerRole = session.getAttribute("role");
		
	    if(headerLoginName != null)
	    {
	    	if(headerRole.equals("관리자"))
	    	{
	    		out.print("<a href='./admin_page.jsp'>관리자 페이지</a>");
		  	}
	    	else if(headerRole.equals("일반회원"))
	    	{
	    		out.print("<a href='./my_page.jsp'>마이페이지</a>");	
	    	}
	    }  
	    %>
    </div>
    <div class="logo">
	    <div > 해안 쓰레기 실시간 지도, 신고 플랫폼 /  
	    <%
	    if(headerLoginName == null)
	    {
	    	out.print("<a href='./login.jsp'>로그인</a>");
	    	out.print(" / ");
	    	out.print("<a href='./sign_up.jsp'>회원가입</a>");
	    }
	    else
	    {
	    	/** String.valueOf() == null이 아닐 경우 .toString()를 호출하고 null일 경우 "null"을 반환함 */
	    	out.print(String.valueOf(headerLoginName) + "님 환영합니다.  ");
	    	out.print("[<a href='./logout_process.jsp'>로그아웃]</a>");
	    }
	    
	    %>
	     
	     </div>
	</div>
</header>