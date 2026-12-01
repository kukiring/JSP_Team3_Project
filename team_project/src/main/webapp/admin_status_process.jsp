<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="./config.jsp" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>처리 중...</title>
</head>
<body>
<%
    request.setCharacterEncoding("UTF-8");

    // 관리자 권한 확인
    String loginUserId = (String) session.getAttribute("id");
    String loginUserRole = (String) session.getAttribute("role");
    if (loginUserId == null || !"관리자".equals(loginUserRole)) {
%>
        <script>
            alert('관리자 권한이 필요합니다.');
            location.href = '<%= request.getContextPath() %>/login.jsp';
        </script>
<%
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        String action = request.getParameter("action");
        int reportId = Integer.parseInt(request.getParameter("report_id"));

        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);
        conn.setAutoCommit(false);

        String successMsg = "";

        if ("accept".equals(action)) {
            // [접수 허용] 접수 완료 -> 청소준비 중
            pstmt = conn.prepareStatement("UPDATE report SET status = '청소준비 중' WHERE report_id = ?");
            pstmt.setInt(1, reportId);
            if (pstmt.executeUpdate() == 0) throw new Exception("해당 신고 내역을 찾을 수 없습니다.");
            pstmt.close();

            successMsg = "신고 번호 #" + reportId + " 건이 청소준비 중 상태로 승인되었습니다.";

        } else if ("reject_apply".equals(action)) {
            // [접수 반려] 접수 완료 -> 접수 대기
            pstmt = conn.prepareStatement("UPDATE report SET status = '접수 대기' WHERE report_id = ?");
            pstmt.setInt(1, reportId);
            if (pstmt.executeUpdate() == 0) throw new Exception("해당 신고 내역을 찾을 수 없습니다.");
            pstmt.close();

            successMsg = "신고 번호 #" + reportId + " 건이 접수 대기 상태로 반려되었습니다.";

        } else if ("approve".equals(action)) {
            // [청소 완료 승인] -> 해결완료
            pstmt = conn.prepareStatement("UPDATE report SET status = '해결완료' WHERE report_id = ?");
            pstmt.setInt(1, reportId);
            if (pstmt.executeUpdate() == 0) throw new Exception("해당 신고 내역을 찾을 수 없습니다.");
            pstmt.close();

            successMsg = "신고 번호 #" + reportId + " 건이 해결완료 승인되었습니다.";

        } else if ("reject".equals(action)) {
            // [청소 완료 반려] -> 접수 대기
            int appNo = Integer.parseInt(request.getParameter("applications_no"));

            pstmt = conn.prepareStatement("DELETE FROM applications WHERE applications_no = ?");
            pstmt.setInt(1, appNo);
            int delResult = pstmt.executeUpdate();
            pstmt.close();

            pstmt = conn.prepareStatement("UPDATE report SET status = '접수 대기' WHERE report_id = ?");
            pstmt.setInt(1, reportId);
            int updResult = pstmt.executeUpdate();
            pstmt.close();

            if (delResult == 0 || updResult == 0) throw new Exception("반려 처리할 내역을 찾을 수 없습니다.");

            successMsg = "접수 번호 #" + appNo + " 건이 반려 처리되었습니다.";

        } else {
            throw new Exception("알 수 없는 요청입니다.");
        }

        conn.commit();
%>
        <script>
            alert('<%= successMsg %>');
            location.href = './admin_page.jsp';
        </script>
<%
    } catch (Exception e) {
        if (conn != null) try { conn.rollback(); } catch (SQLException ex) {}
        e.printStackTrace();
        String errMsg = (e.getMessage() != null) 
            ? e.getMessage().replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"").replace("\r", "").replace("\n", " ") 
            : "알 수 없는 오류";
%>
        <script>
            alert('처리 중 오류가 발생했습니다: <%= errMsg %>');
            history.back();
        </script>
<%
    } finally {
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) {}
    }
%>
</body>
</html>