<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.time.*" %>
<%@ page import="javafile.Report" %>
<!-- api키나 오라클 유저 비밀번호 부분 따로 관리 -->
<%@ include file="./config.jsp" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원 가입 중...</title>
<!-- 스타일태그 분리 main.css-->
<link rel="stylesheet" href="${pageContext.request.contextPath}/stylefile/main.css"> 
</head>
<body>
<div class="page">
    <%@ include file="/header.jsp" %>
    <div class="main">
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
		<%
			/** 입력한 id, passwd 가져오기 */
			String id = request.getParameter("id");
			String passwd = request.getParameter("passwd");
			String name = request.getParameter("name");;
			String adminCode = request.getParameter("admin_code");
			String role = null;
			
			/** 관리자 코드를 정확히 입력했을 경우 권한을 관리자로, 아니면 일반 사용자로 설정 */
			if(adminCode.equals("admin1234"))
			{
				role = "관리자";
			}
			else
			{
				role = "일반회원";
			}
			
			/** jDBC 드라이버 로드 */
	        Class.forName("oracle.jdbc.driver.OracleDriver");
			
			/** DB 이용을 위한 준비 */
			Connection conn = null;
			
			/** id 탐색을 위한 변수 */
			PreparedStatement idPstmt = null;
			ResultSet rs = null;
			String searchIdSql = "SELECT * FROM member WHERE id = ?";
					
			/** 계정 정보 추가를 위한 변수 */
			PreparedStatement pstmt = null;
			
			try
			{
		        conn = DriverManager.getConnection(url, user, pw);
		        /** 자동 커밋 off - commit를 개발자가 직접 호출. 자동 커밋이면 rollback이 불가. */
				conn.setAutoCommit(false);
				
		        /** 동일한 ID가 있는지 탐색 */
		        idPstmt = conn.prepareStatement(searchIdSql);
				idPstmt.setString(1, id);
				rs = idPstmt.executeQuery();
				
				/** 
				 * 결과가 존재하지 않을 경우(일치하는 ID가 존재하지 않을 경우. sql 결과가 없으면 
				 * next 실행 시 false가 반환됨) 입력받은 내용을 DB에 저장.
				 */
				if(!rs.next())
				{
					String sql = "INSERT INTO member (member_name, id, password, role)"
							+ " VALUES (?, ?, ?, ?)";
					
					pstmt = conn.prepareStatement(sql);
					pstmt.setString(1, name);
					pstmt.setString(2, id);
					pstmt.setString(3, passwd);
					pstmt.setString(4, role);

					/** DB 갱신 후 갱신된 줄 수를 가져오기. 성공적으로 회원 가입했는지 검사 후 실패했으면 롤백, 아니면 커밋 */
					int p = pstmt.executeUpdate();  
		            if(p > 0) {
		                conn.commit();
		                System.out.println("회원 가입 성공");
		            } // if 
		            else {
		                conn.rollback();
		                System.out.println("회원 가입 실패");
		                out.print("<script>alert('회원 가입 실패');");
		    			out.print("location.href = './home_page.jsp';");		
		    			out.print("</script>");
		            }// else
				}// if
				else
				{
					System.out.println("사용할 수 없는 아이디입니다.");
					out.print("<script>alert('사용할 수 없는 아이디입니다.');");
					out.print("location.href = './home_page.jsp';");		
					out.print("</script>");
				}// else
			}//try
			catch(SQLException e)
			{
				/** 예외 발생 시 롤백 */
				try {
					conn.rollback();
				} catch (SQLException e1) {
					// TODO Auto-generated catch block
					e1.printStackTrace();
					out.print("<script>alert('DB 접속 오류 & 롤백 실패');");
					out.print("location.href = './home_page.jsp';");		
					out.print("</script>");
				}
				System.out.println("DB 접속 오류");
				e.printStackTrace();
				out.print("<script>alert('DB 접속 오류');");
				out.print("location.href = './home_page.jsp';");		
				out.print("</script>");
			}//catch
			finally
			{
				try {
						/** 마지막에 무조건 DB 닫기 */
						if(pstmt != null)
						{
							pstmt.close();
						}
						if(rs != null)
						{
							rs.close();
						}
						if(idPstmt != null)
						{
							idPstmt.close();
						}
						if(conn != null)
						{
							conn.close();
						}
				} 
				catch (SQLException e) {
					// TODO Auto-generated catch block
					System.out.println("DB 종료 오류");
					e.printStackTrace();
					out.print("<script>alert('DB 접속 오류');");
					out.print("location.href = './home_page.jsp';");		
					out.print("</script>");
				}// catch
			}// finally
			
			/** 성공 메시지 띄우고 이동 */
			out.print("<script>alert('회원 가입 성공');");
			out.print("location.href = './home_page.jsp';");		
			out.print("</script>");
		%>
    </div><!-- /div class="main" -->
</div><!-- /div class="page" -->



</body>
</html>
