<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="javafile.Report" %>
<%@ page import="javafile.ApplicationDTO" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>관리자 페이지 - 통합 관리</title>
<%@ include file="./config.jsp" %>
<link rel="stylesheet" href="./stylefile/page.css">

<%
    request.setCharacterEncoding("UTF-8");
    String loginUserId = (String) session.getAttribute("id");
    String loginUserName = (String) session.getAttribute("name");
    String loginUserRole = (String) session.getAttribute("role");

    // 관리자 권한 확인
    if (loginUserId == null || !"관리자".equals(loginUserRole)) {
        out.println("<script>");
        out.println("alert('관리자 로그인이 필요합니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }

    List<ApplicationDTO> allApplications = new ArrayList<ApplicationDTO>();
    List<Report> applyReports = new ArrayList<Report>(); // 승인 대기 중인 '접수 완료' 목록
    List<Report> allReports = new ArrayList<Report>();

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);

        // 1. 청소 완료 접수 전체 조회
        String appSql = "SELECT a.applications_no, a.member_id, a.title, a.report_id, "
                      + "       r.title AS report_title, r.status, "
                      + "       TO_CHAR(a.reg_date, 'YYYY-MM-DD') AS reg_date "
                      + "FROM applications a "
                      + "INNER JOIN report r ON a.report_id = r.report_id "
                      + "ORDER BY a.applications_no DESC";
        pstmt = conn.prepareStatement(appSql);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            ApplicationDTO app = new ApplicationDTO();
            app.setApplicationsNo(rs.getInt("applications_no"));
            app.setMemberId(rs.getString("member_id"));
            app.setTitle(rs.getString("title"));
            app.setReportId(rs.getInt("report_id"));
            app.setReportTitle(rs.getString("report_title"));
            app.setRegDate(rs.getString("reg_date"));
            app.setReportStatus(rs.getString("status"));
            allApplications.add(app);
        }
        rs.close();
        pstmt.close();

        // 2. 전체 신고글 조회
        String reportSql = "SELECT report_id, member_id, title, latitude, longitude, status, "
                         + "       TO_CHAR(reg_date, 'YYYY-MM-DD') AS reg_date "
                         + "FROM report "
                         + "ORDER BY report_id DESC";
        pstmt = conn.prepareStatement(reportSql);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            Report report = new Report();
            report.setReport_Id(rs.getInt("report_id"));
            report.setMember_Id(rs.getString("member_id"));
            report.setTitle(rs.getString("title"));
            report.setLatitude(rs.getString("latitude"));
            report.setLongitude(rs.getString("longitude"));
            report.setStatus(rs.getString("status"));
            report.setReg_Date(rs.getString("reg_date"));
            allReports.add(report);

            // '접수 완료' 상태인 건만 별도 추출 (관리자 허용 -> 청소준비 중 전환 대기)
            String cleanStatus = (report.getStatus() == null) ? "" : report.getStatus().replace(" ", "");
            if ("접수완료".equals(cleanStatus)) {
                applyReports.add(report);
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>

<script>
    // 접수 허용 ('접수 완료' -> '청소준비 중')
    function allowApply(reportId) {
        if (confirm("신고 번호 #" + reportId + " 건을 허용하여 '청소준비 중' 상태로 변경하시겠습니까?")) {
            location.href = "./admin_status_process.jsp?action=accept&report_id=" + reportId;
        }
    }

    // 접수 반려 ('접수 완료' -> '접수 대기')
    function rejectApply(reportId) {
        if (confirm("신고 번호 #" + reportId + " 건을 '접수 대기' 상태로 반려하시겠습니까?")) {
            location.href = "./admin_status_process.jsp?action=reject_apply&report_id=" + reportId;
        }
    }

    function confirmComplete(reportId) {
        if (confirm("신고 번호 #" + reportId + " 건을 '해결완료' 상태로 변경하시겠습니까?")) {
            location.href = "./admin_status_process.jsp?action=approve&report_id=" + reportId;
        }
    }

    function Delete_Account() {
        location.href = "<%= request.getContextPath() %>/delete_account.jsp";
    }
</script>
</head>
<body>
    <div class="page-wrapper">
        <%@ include file="/header.jsp" %>

        <div class="mypage-container">
            <!-- 상단 관리자 요약 -->
            <div class="profile-box">
                <div class="profile-info">
                    <h2><%= loginUserName != null ? loginUserName : "통합" %> 관리자님 <span>(전체 구역 담당)</span></h2>
                    <p>전국 해안 쓰레기 신고 및 청소 완료 접수 승인 통합 관리 페이지입니다.</p>
                </div>
                <div class="summary-boxes">
                    <div class="summary-item">
                        <span class="label">전체 신고 내역</span>
                        <span class="count"><%= allReports.size() %>건</span>
                    </div>
                    <div class="summary-item">
                        <span class="label">접수 완료 (승인 대기)</span>
                        <span class="count"><%= applyReports.size() %>건</span>
                    </div>
                    <div class="summary-item">
                        <span class="label">청소 완료 접수</span>
                        <span class="count"><%= allApplications.size() %>건</span>
                    </div>
                </div>
            </div>

            <!-- 1. 청소 완료 접수 승인 목록 -->
            <div class="board-section">
                <div class="section-header">
                    <h3>청소 완료 접수 확인 및 승인</h3>
                </div>

                <table class="my-table">
                    <thead>
                        <tr>
                            <th width="8%">접수번호</th>
                            <th width="22%">원본 신고글</th>
                            <th width="32%">청소 접수 제목</th>
                            <th width="12%">신청자</th>
                            <th width="12%">접수일</th>
                            <th width="14%">상태 / 처리</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (allApplications.isEmpty()) { %>
                            <tr>
                                <td colspan="6" class="empty-msg">접수된 청소 완료 내역이 없습니다.</td>
                            </tr>
                        <% } else { 
                            for (ApplicationDTO app : allApplications) { 
                                String currentStatus = app.getReportStatus();
                                String cleanAppSt = (currentStatus == null) ? "" : currentStatus.replace(" ", "");
                                String appBadgeStyle = "background-color:#e5e7eb; color:#4b5563; font-weight:bold;";
                                if ("해결완료".equals(cleanAppSt)) {
                                    appBadgeStyle = "background-color:#d1fae5; color:#065f46; font-weight:bold;";
                                } else if ("청소준비중".equals(cleanAppSt)) {
                                    appBadgeStyle = "background-color:#dbeafe; color:#1d4ed8; font-weight:bold;";
                                } else if ("접수완료".equals(cleanAppSt)) {
                                    appBadgeStyle = "background-color:#e0f2fe; color:#0284c7; font-weight:bold;";
                                }
                        %>
                            <tr>
                                <td><%= app.getApplicationsNo() %></td>
                                <td class="target-col">
                                    <a href="./report_board.jsp?report_id=<%= app.getReportId() %>">
                                        #<%= app.getReportId() %> <%= app.getReportTitle() %>
                                    </a>
                                </td>
                                <td class="title-col">
                                    <a href="./clean_detail.jsp?applications_no=<%= app.getApplicationsNo() %>">
                                        <%= app.getTitle() %>
                                    </a>
                                </td>
                                <td><%= app.getMemberId() %></td>
                                <td><%= app.getRegDate() %></td>
                                <td>
                                    <a href="./clean_detail.jsp?applications_no=<%= app.getApplicationsNo() %>" style="text-decoration: none;">
                                        <span class="badge-type" style="<%= appBadgeStyle %>">
                                            <%= (currentStatus != null) ? currentStatus : "접수 대기" %>
                                        </span>
                                    </a>
                                </td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>
            </div>

            <!-- 2. 접수 신청 목록 (관리자 허용 대기) -->
            <div class="board-section">
                <div class="section-header">
                    <h3>접수 신청 목록 (승인 대기)</h3>
                </div>

                <table class="my-table">
                    <thead>
                        <tr>
                            <th width="10%">신고번호</th>
                            <th width="14%">상태</th>
                            <th width="36%">신고 제목</th>
                            <th width="12%">작성자</th>
                            <th width="12%">신고일</th>
                            <th width="16%">승인 처리</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (applyReports.isEmpty()) { %>
                            <tr>
                                <td colspan="6" class="empty-msg">승인 대기 중인 접수 신청 내역이 없습니다.</td>
                            </tr>
                        <% } else { 
                            for (Report item : applyReports) { 
                        %>
                            <tr>
                                <td><%= item.getReport_Id() %></td>
                                <td>
                                    <span class="badge-type" style="background-color:#e0f2fe; color:#0284c7; font-weight:bold;">
                                        <%= item.getStatus() %>
                                    </span>
                                </td>
                                <td class="title-col">
                                    <a href="./report_board.jsp?report_id=<%= item.getReport_Id() %>">
                                        <%= item.getTitle() %>
                                    </a>
                                </td>
                                <td><%= item.getMember_Id() %></td>
                                <td><%= item.getReg_Date() %></td>
                                <td>
                                    <button type="button" class="btn-small" style="background-color:#2563eb; color:#fff; border:none; cursor:pointer;"
                                            onclick="allowApply(<%= item.getReport_Id() %>)">
                                        허용
                                    </button>
                                    <button type="button" class="btn-small" style="margin-left:4px; cursor:pointer;"
                                            onclick="rejectApply(<%= item.getReport_Id() %>)">
                                        반려
                                    </button>
                                </td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>
            </div>

            <!-- 3. 전체 신고 목록 -->
            <div class="board-section">
                <div class="section-header">
                    <h3>전체 신고 목록</h3>
                </div>

                <table class="my-table">
                    <thead>
                        <tr>
                            <th width="10%">신고번호</th>
                            <th width="15%">현재 상태</th>
                            <th width="45%">신고 제목</th>
                            <th width="15%">신고자</th>
                            <th width="15%">신고일</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (allReports.isEmpty()) { %>
                            <tr>
                                <td colspan="5" class="empty-msg">등록된 신고가 없습니다.</td>
                            </tr>
                        <% } else { 
                            for (Report item : allReports) { 
                                String st = (item.getStatus() != null) ? item.getStatus() : "접수 대기";
                                String cleanSt = st.replace(" ", "");
                                String badgeStyle = "background-color:#e5e7eb; color:#4b5563; font-weight:bold;"; // 기본: 접수 대기 (회색)
                                if ("해결완료".equals(cleanSt)) {
                                    badgeStyle = "background-color:#d1fae5; color:#065f46; font-weight:bold;"; // 초록색
                                } else if ("청소준비중".equals(cleanSt)) {
                                    badgeStyle = "background-color:#dbeafe; color:#1d4ed8; font-weight:bold;"; // 파란색
                                } else if ("접수완료".equals(cleanSt)) {
                                    badgeStyle = "background-color:#e0f2fe; color:#0284c7; font-weight:bold;"; // 연한 하늘색
                                }
                        %>
                            <tr>
                                <td><%= item.getReport_Id() %></td>
                                <td>
                                    <span class="badge-type" style="<%= badgeStyle %>">
                                        <%= st %>
                                    </span>
                                </td>
                                <td class="title-col">
                                    <a href="./report_board.jsp?report_id=<%= item.getReport_Id() %>">
                                        <%= item.getTitle() %>
                                    </a>
                                </td>
                                <td><%= item.getMember_Id() %></td>
                                <td><%= item.getReg_Date() %></td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>
            </div>

            <div class="withdraw-section" style="margin-top: 24px; text-align: right;">
                <button type="button" class="btn-small btn-withdraw" onclick="Delete_Account()">
                    회원 탈퇴
                </button>
            </div>
        </div>
    </div>
</body>
</html>