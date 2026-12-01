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
        	<%
        	/** 현재 아이디에 해당하는 회원 데이터 가져오기 */
			String userID = (String)session.getAttribute("id");

        	/** jDBC 드라이버 로드 */
	        Class.forName("oracle.jdbc.driver.OracleDriver");
        	
        	/** DB 이용을 위한 준비 */
        	Connection conn = null;
    		PreparedStatement pstmt = null;
    		
    		try {
    			conn = DriverManager.getConnection(url, user, pw);
    			/** 자동 커밋 off - commit를 개발자가 직접 호출. 자동 커밋이면 rollback이 불가. */
				conn.setAutoCommit(false);
    			
    			/** 현재 아이디에 해당하는 열을 삭제 */
    			String sql = "DELETE FROM member "
    						+ "WHERE id = ?";

    			pstmt = conn.prepareStatement(sql);
    			pstmt.setString(1, userID);
    			
                int p = pstmt.executeUpdate();  //갱신
                if(p > 0) {
                    conn.commit();
                    System.out.println("회원 탈퇴 성공");
                    out.print("<script>alert('회원 탈퇴 성공');");
        			out.print("location.href = './home_page.jsp';");		
        			out.print("</script>");
                    
                    /** 성공했을 경우 로그인 정보를 초기화 */
        			/** 세션에 저장된 로그인 정보 삭제 */
        			session.removeAttribute("name");
        			session.removeAttribute("id");
        			session.removeAttribute("role");
                } else {
                    conn.rollback();
                    System.out.println("회원 탈퇴 실패");
                    out.print("<script>alert('회원 탈퇴 실패');");
        			out.print("location.href = './home_page.jsp';");		
        			out.print("</script>");
                }
    		}// try 
    		catch (SQLException e) {
    			// TODO Auto-generated catch block
    			/** 예외 발생 시 롤백 */
    			try {
    				conn.rollback();
    			} catch (SQLException e1) {
    				// TODO Auto-generated catch block
    				e1.printStackTrace();
    			}
                System.out.println("회원 탈퇴 오류");
                out.print("<script>alert('회원 탈퇴 오류');");
    			out.print("location.href = './home_page.jsp';");		
    			out.print("</script>");
    			e.printStackTrace();
    		}// catch
    		finally
    		{
    			try {
    				if(pstmt != null)
    				{
    					pstmt.close();
    				}
    				if(conn != null)
					{
						conn.close();
					}
    			} catch (SQLException e) {
    				// TODO Auto-generated catch block
    				e.printStackTrace();
    			}
    		}// finally
        	%>
        	</div>
        </div><!-- /div class="login" -->
    </div><!-- /div class="main" -->
</div><!-- /div class="page" -->



</body>
</html>