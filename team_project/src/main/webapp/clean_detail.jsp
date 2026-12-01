<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ include file="./config.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 세션 및 관리자 권한 확인
    String loginUserId = (String) session.getAttribute("id");
    String loginUserRole = (String) session.getAttribute("role");
    
    // 관리자만 접수를 해결완료 혹은 반려 할수 있음. 하지만 해당 접수를 작성한 유저도 자신이 작성한 접수글을 볼수 있어야함. 
    //세션으로 유저인지 어드민인지 확인후 접수 처리 버튼을 활성화 할지 비활성화 할지 결정함.
    
    boolean isAdmin = (loginUserId != null && "관리자".equals(loginUserRole));

    // 이미지 업로드 경로 설정
    String uploadPath = "/clean_image_uploadfile/";

    // 파라미터 검증
    String appNoStr = request.getParameter("applications_no");
    if (appNoStr == null || appNoStr.trim().isEmpty()) {
        out.println("<script>");
        out.println("alert('잘못된 접근입니다. (접수 번호 누락)');");
        out.println("history.back();");
        response.sendRedirect("./home_page.jsp");
        out.println("</script>");
        return;
    }

    int appNo = 0;
    try {
        appNo = Integer.parseInt(appNoStr);
    } catch (NumberFormatException e) {
        out.println("<script>");
        out.println("alert('유효하지 않은 접수 번호입니다.');");
        out.println("history.back();");
        response.sendRedirect("./home_page.jsp");
        out.println("</script>");
        return;
    }

    // 조회 데이터를 담을 변수
    String memberId = "";
    String title = "";
    String content = "";
    String regDate = "";
    int reportId = 0;
    String reportTitle = "";
    String reportWasteType = "";
    String reportStatus = "";
    List<String> imageList = new ArrayList<String>();

    boolean exists = false;

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);

        // applications 및 연결된 report 정보 조회
        String sql = "SELECT a.applications_no, a.member_id, a.title, a.content, "
                   + "       a.report_id, TO_CHAR(a.reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date, "
                   + "       r.title AS report_title, r.waste_type, r.status AS report_status "
                   + "FROM applications a "
                   + "INNER JOIN report r ON a.report_id = r.report_id "
                   + "WHERE a.applications_no = ?";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, appNo);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            exists = true;
            memberId = rs.getString("member_id");
            title = rs.getString("title");
            content = rs.getString("content");
            regDate = rs.getString("reg_date");
            reportId = rs.getInt("report_id");
            reportTitle = rs.getString("report_title");
            reportWasteType = rs.getString("waste_type");
            reportStatus = rs.getString("report_status");
        }
        rs.close();
        pstmt.close();

        // 청소 접수 첨부 이미지 목록 조회 (applications_image_file 테이블)
        if (exists) {
            String imgSql = "SELECT file_name FROM applications_image_file "
                          + "WHERE applications_no = ? ORDER BY file_id ASC";
            pstmt = conn.prepareStatement(imgSql);
            pstmt.setInt(1, appNo);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                String fileName = rs.getString("file_name");
                if (fileName != null && !fileName.trim().isEmpty()) {
                    imageList.add(fileName);
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }

    if (!exists) {
        out.println("<script>");
        out.println("alert('존재하지 않거나 이미 반려(삭제)된 접수 내역입니다.');");
        out.println("history.back();");
        response.sendRedirect("./home_page.jsp");
        out.println("</script>");
        return;
    }

    boolean isDone = "해결완료".equals(reportStatus);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>청소 완료 접수 상세 - #<%= appNo %></title>
<!-- 마이페이지 css파일 일부 공유 -->
<link rel="stylesheet" href="./stylefile/page.css">
<link rel="stylesheet" href="./stylefile/clean_detail.css">


<script>
	//관리자용 접수 관리 버튼 함수.
    function confirmComplete(reportId) {
        if (confirm("신고 번호 #" + reportId + " 건을 '해결완료' 상태로 승인하시겠습니까?")) {
            location.href = "./admin_status_process.jsp?action=approve&report_id=" + reportId;
        }
    }

    function confirmReject(appNo, reportId) {
        if (confirm("접수 번호 #" + appNo + " 건을 반려 처리하시겠습니까?\n(반려 시 접수 내역과 첨부 사진이 삭제되며 원본 신고는 다시 '접수' 상태로 돌아갑니다.)")) {
            location.href = "./admin_status_process.jsp?action=reject&applications_no=" + appNo + "&report_id=" + reportId;
        }
    }
    
</script>
</head>
<body>
    <div class="page-wrapper">
        <%@ include file="/header.jsp" %>

        <div class="detail-container">
            <div class="detail-header">
                <div class="meta-top">
                    <span style="font-size:13px; color:#6b7280;">청소 완료 접수 #<%= appNo %></span>
                    <% if (isDone) { %>
                        <span class="badge-type" style="background-color:#d1fae5; color:#065f46; font-weight:bold;">
                            해결완료
                        </span>
                    <% } else { %>
                        <span class="badge-type" style="background-color:#fef3c7; color:#92400e; font-weight:bold;">
                            승인대기 (<%= reportStatus != null ? reportStatus : "접수" %>)
                        </span>
                    <% } %>
                </div>
                <h2><%= title %></h2>
                <div class="meta-info">
                    <span><strong>신청자:</strong> <%= memberId %></span>
                    <span><strong>접수일시:</strong> <%= regDate %></span>
                </div>
            </div>

            <!-- 연결된 원본 신고글 바로가기 -->
            <div class="target-report-box">
                <div>
                    <span style="font-size:13px; color:#64748b; display:block; margin-bottom:4px;">
                        대상 해안 쓰레기 신고 [<%= reportWasteType %>]
                    </span>
                    <a href="./report_detail.jsp?report_id=<%= reportId %>">
                        #<%= reportId %> <%= reportTitle %> &rarr;
                    </a>
                </div>
            </div>
			<!-- 톰캣 서버 내부 디렉터리에 파일 저장하여 사용. -->
            <!-- 청소 인증 이미지 목록 (applications_image_file) -->
            <% if (!imageList.isEmpty()) { %>
                <div class="detail-images">
                    <% for (String imgFile : imageList) { 
                        String cleanFileName = imgFile.startsWith("/") ? imgFile.substring(1) : imgFile;
                    %>	
                        <img src="<%= request.getContextPath() + uploadPath + cleanFileName %>" alt="청소 완료 인증 사진">
                    <% } %>
                </div>
            <% } %>

            <!-- 청소 활동 상세 내용 -->
            <div class="detail-body"><%= (content != null && !content.trim().isEmpty()) ? content : "작성된 상세 내용이 없습니다." %></div>

            <!-- 하단 버튼 영역 -->
            <div class="btn-group">
                <button type="button" class="btn-action btn-list" onclick="history.back()">목록으로</button>
				<!-- 유저 롤이 관리자이면서 해당 접수글이 해결완료가 아닌 경우만 버튼을 띄움 -->
                <% if (loginUserId != null && "관리자".equals(loginUserRole) && !"해결완료".equals(reportStatus)) { %>
                    <div>
                        <button type="button" class="btn-action btn-approve" onclick="confirmComplete(<%= reportId %>)">
                            해결 완료 승인
                        </button>
                        <button type="button" class="btn-action btn-reject" onclick="confirmReject(<%= appNo %>, <%= reportId %>)">
                            접수 반려
                        </button>
                    </div>
                <% } %>
            </div>
        </div>
    </div>
</body>
</html>