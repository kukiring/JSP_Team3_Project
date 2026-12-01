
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
    
    if(loginUserId == null || loginUserName == null){
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }
    
    // 청소 완료 인증 사진 저장 경로 설정
    String uploadPath = application.getRealPath("/clean_image_uploadfile");
    File uploadDir = new File(uploadPath);
    if (!uploadDir.exists()) {
        uploadDir.mkdirs();
    }

    int maxSize = 100 * 1024 * 1024; // 최대 100MB
    String encType = "UTF-8";

    String reportIdStr = null;
    String title = null;
    String content = null;
    List<String> savedFileNames = new ArrayList<String>();
    
    try {
        MultipartRequest multi = new MultipartRequest(
            request,
            uploadPath,
            maxSize,
            encType,
            new DefaultFileRenamePolicy()
        );

        reportIdStr = multi.getParameter("report_id");
        title = multi.getParameter("title");
        content = multi.getParameter("content");

        // 필수 데이터 검증
        if (reportIdStr == null || reportIdStr.trim().isEmpty() ||
            title == null || title.trim().isEmpty() ||
            content == null || content.trim().isEmpty()) {
            out.println("<script>");
            out.println("alert('모든 필수 항목을 입력해주세요.');");
            out.println("history.back();");
            out.println("</script>");
            return;
        }

      //에뮬레이션 명시적으로 경고 끔. // 어처피 무조건 String 타입만 들어오기 때문에 
      @SuppressWarnings("unchecked")
        Enumeration<String> files = multi.getFileNames();
        while (files.hasMoreElements()) {
            String name = files.nextElement();
            String savedFileName = multi.getFilesystemName(name);
            if (savedFileName != null) {
                savedFileNames.add(savedFileName);
            }
        }

        // 최소 1장 필수 첨부 서버 측 재검증
        if (savedFileNames.isEmpty()) {
            out.println("<script>");
            out.println("alert('청소 완료 인증 사진을 최소 1장 첨부해 주세요.');");
            out.println("history.back();");
            out.println("</script>");
            return;
        }

    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>");
        out.println("alert('파일 업로드에 실패했습니다.');");
        out.println("history.back();");
        out.println("</script>");
        return;
    }
    
    int reportId = Integer.parseInt(reportIdStr.trim());

    // DB 저장 SQL (applications, applications_image_file)
    String appSql = "INSERT INTO applications (member_id, title, content, report_id) VALUES (?, ?, ?, ?)";
    String fileSql = "INSERT INTO applications_image_file (applications_no, file_name) VALUES (?, ?)";

    Connection conn = null;
    PreparedStatement pstmtApp = null;
    PreparedStatement pstmtFile = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);
        conn.setAutoCommit(false); // 트랜잭션 시작

        // applications 테이블 INSERT 후 생성된 PK(applications_no) 가져오기
        String[] pkCol = {"applications_no"};
        pstmtApp = conn.prepareStatement(appSql, pkCol);
        pstmtApp.setString(1, loginUserId);
        pstmtApp.setString(2, title);
        pstmtApp.setString(3, content);
        pstmtApp.setInt(4, reportId);
        
        pstmtApp.executeUpdate();

        int applicationsNo = -1;
        rs = pstmtApp.getGeneratedKeys();
        if (rs.next()) {
            applicationsNo = rs.getInt(1);
        } 
        
        // applications_image_file 테이블에 첨부 파일 일괄 INSERT
        if (!savedFileNames.isEmpty() && applicationsNo != -1) {
            pstmtFile = conn.prepareStatement(fileSql);
            for (String savedFileName : savedFileNames) {
                pstmtFile.setInt(1, applicationsNo);
                pstmtFile.setString(2, savedFileName);
                pstmtFile.addBatch();
            }
            pstmtFile.executeBatch();
        }
        
        conn.commit(); // 커밋

    } catch (Exception e) {
        e.printStackTrace();
        if (conn != null) {
            try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
        
        // DB 저장 실패 시 업로드된 파일 정리 (선택적 안전장치)
        for (String savedFileName : savedFileNames) {
            File uploadedFile = new File(uploadPath, savedFileName);
            if (uploadedFile.exists()) uploadedFile.delete();
        }

        out.println("<script>");
        out.println("alert('청소 완료 접수 저장에 실패했습니다. 대상 신고 번호를 확인해 주세요.');");
        out.println("history.back();");
        out.println("</script>");
        return;
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmtFile != null) try { pstmtFile.close(); } catch (SQLException e) {}
        if (pstmtApp != null) try { pstmtApp.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }

    // 등록 완료 후 마이페이지(또는 청소 완료 게시판)로 이동
    out.println("<script>");
    out.println("alert('청소 완료 접수가 등록되었습니다. 관리자 확인 후 해결완료 처리됩니다.');");
    out.println("location.href='./report_board.jsp';");
    out.println("</script>");
%>