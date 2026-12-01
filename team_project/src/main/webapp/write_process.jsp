<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="com.oreilly.servlet.*" %>
<%@ page import="com.oreilly.servlet.multipart.*" %>
<%@ page import="java.io.File" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>

<%@ include file="./config.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    String loginUserId = (String) session.getAttribute("id");
    String loginUserName = (String) session.getAttribute("name");

    if (loginUserId == null || loginUserName == null) {
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }

    // multipart/form-data 요청인지 확인 (직접 URL 접속 등 예외 방지)
    String contentType = request.getContentType();
    if (contentType == null || !contentType.toLowerCase().startsWith("multipart/")) {
        out.println("<script>");
        out.println("alert('잘못된 접근입니다. 신고 작성 페이지를 이용해 주세요.');");
        out.println("location.href='./write.jsp';");
        out.println("</script>");
        return;
    }

    // 파일 저장 경로 설정
    String uploadPath = application.getRealPath("/write_image_uploadfile");
    File uploadDir = new File(uploadPath);
    if (!uploadDir.exists()) {
        uploadDir.mkdirs();
    }

    int maxSize = 100 * 1024 * 1024; // 업로드 최대 용량 100MB
    String encType = "UTF-8";

    String title = null;
    String wasteType = null;
    String latitude = null;
    String longitude = null;
    String content = null;

    List<String> savedFileNames = new ArrayList<>();

    try {
        MultipartRequest multi = new MultipartRequest(
            request,
            uploadPath,
            maxSize,
            encType,
            new DefaultFileRenamePolicy()
        );

        title = multi.getParameter("title");
        wasteType = multi.getParameter("wasteType");
        latitude = multi.getParameter("latitude");
        longitude = multi.getParameter("longitude");
        content = multi.getParameter("content");

        // 필수 데이터 검증
        if (title == null || title.trim().isEmpty() ||
            wasteType == null || wasteType.trim().isEmpty() ||
            latitude == null || latitude.trim().isEmpty() ||
            longitude == null || longitude.trim().isEmpty() ||
            content == null || content.trim().isEmpty()) {

            out.println("<script>");
            out.println("alert('모든 항목을 입력해주세요.');");
            out.println("location.href='" + request.getContextPath() + "/write.jsp';");
            out.println("</script>");
            return;
        }

        Enumeration<?> files = multi.getFileNames();
        while (files.hasMoreElements()) {
            String name = (String) files.nextElement();
            String savedFileName = multi.getFilesystemName(name);
            if (savedFileName != null) {
                savedFileNames.add(savedFileName);
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>");
        out.println("alert('파일 업로드에 실패했습니다.');");
        out.println("location.href='./write.jsp';");
        out.println("</script>");
        return;
    }

    // DB 저장 처리 (초기 상태를 '접수 대기'로 명시)
    String report_sql = "INSERT INTO report(member_id, title, waste_type, latitude, longitude, content, status) "
                      + "VALUES (?, ?, ?, ?, ?, ?, '접수 대기')";
    String fileSql = "INSERT INTO image_file (report_id, file_name) VALUES (?, ?)";

    Connection conn = null;
    PreparedStatement pstmt_Report = null;
    PreparedStatement pstmt_File = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);
        conn.setAutoCommit(false);

        String[] report_primaryk = {"report_id"};
        pstmt_Report = conn.prepareStatement(report_sql, report_primaryk);

        pstmt_Report.setString(1, loginUserId);
        pstmt_Report.setString(2, title);
        pstmt_Report.setString(3, wasteType);
        pstmt_Report.setString(4, latitude);
        pstmt_Report.setString(5, longitude);
        pstmt_Report.setString(6, content);

        pstmt_Report.executeUpdate();

        int ReportId = -1;
        rs = pstmt_Report.getGeneratedKeys();
        if (rs.next()) {
            ReportId = rs.getInt(1);
        }

        if (!savedFileNames.isEmpty() && ReportId != -1) {
            pstmt_File = conn.prepareStatement(fileSql);
            for (String savedFileName : savedFileNames) {
                pstmt_File.setInt(1, ReportId);
                pstmt_File.setString(2, savedFileName);
                pstmt_File.addBatch();
            }
            pstmt_File.executeBatch();
        }

        conn.commit();

    } catch (Exception e) {
        e.printStackTrace();
        if (conn != null) {
            try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
        out.println("<script>");
        out.println("alert('DB저장에 실패했습니다.');");
        out.println("location.href='./write.jsp';");
        out.println("</script>");
        return;
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt_File != null) try { pstmt_File.close(); } catch (SQLException e) {}
        if (pstmt_Report != null) try { pstmt_Report.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }

    response.sendRedirect("./report_board.jsp");
%>