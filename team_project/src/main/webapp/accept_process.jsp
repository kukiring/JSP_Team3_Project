<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="./config.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 확인
    String id = (String) session.getAttribute("id");
    if (id == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='" + request.getContextPath() + "/login.jsp';</script>");
        return;
    }


    int reportId = 0;
    try {
        reportId = Integer.parseInt(request.getParameter("report_id"));
    } catch (Exception e) {
        reportId = 0;
    }

    if (reportId <= 0) {
        out.println("<script>alert('잘못된 요청입니다.'); history.back();</script>");
        return;
    }

    // DB 업데이트 접수 대기 -> 접수 완료
    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);

        String sql = "UPDATE report SET status = '접수 완료' WHERE report_id = ? AND REPLACE(status, ' ', '') IN ('접수대기', '접수')";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, reportId);

        int result = pstmt.executeUpdate();

        if (result > 0) {
            out.println("<script>");
            out.println("alert('접수 완료 처리되었습니다. 관리자 승인 후 청소 준비가 진행됩니다.');");
            out.println("location.href='report_board.jsp?report_id=" + reportId + "';");
            out.println("</script>");
        } else {
            out.println("<script>alert('이미 신청되었거나 처리할 수 없는 상태입니다.'); history.back();</script>");
        }

    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('처리 중 오류가 발생했습니다.'); history.back();</script>");
    } finally {
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>