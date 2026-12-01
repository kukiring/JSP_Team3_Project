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

    // 관리자 권한 확인 (단락 평가 || 및 Null-safe 비교 적용)
    if (loginUserId == null || !"관리자".equals(loginUserRole)) {
        out.println("<script>");
        out.println("alert('관리자 로그인이 필요합니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }

    List<ApplicationDTO> allApplications = new ArrayList<ApplicationDTO>();
    List<Report> allReports = new ArrayList<Report>();
    
    Map<Integer, String> reportStatusMap = new HashMap<Integer, String>();

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);

        //청소 완료 접수 전체 조회
        String appSql = "SELECT a.applications_no, a.member_id, a.title, a.report_id, "
                      + "       r.title AS report_title, r.status, "
                      + "       TO_CHAR(a.reg_date, 'YYYY-MM-DD') AS reg_date "
                      + "FROM applications a "
                      + "INNER JOIN report r ON a.report_id = r.report_id "
                      + "ORDER BY a.applications_no DESC";
        pstmt = conn.prepareStatement(appSql);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            int rId = rs.getInt("report_id");

            	ApplicationDTO app = new ApplicationDTO();
                app.setApplicationsNo(rs.getInt("applications_no"));
                app.setMemberId(rs.getString("member_id"));
                app.setTitle(rs.getString("title"));
                
                app.setReportId(rId);
                app.setReportTitle(rs.getString("report_title"));
                app.setRegDate(rs.getString("reg_date"));
                    
                allApplications.add(app);
                reportStatusMap.put(rId, rs.getString("status"));
            
        }
        rs.close();
        pstmt.close();

        // 전체 신고글 조회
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
    function confirmComplete(reportId) {
        if (confirm("신고 번호 #" + reportId + " 건을 '해결완료' 상태로 변경하시겠습니까?")) {
            location.href = "./admin_status_process.jsp?report_id=" + reportId;
        }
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
                        <span class="label">청소 완료 접수</span>
                        <span class="count"><%= allApplications.size() %>건</span>
                    </div>
                </div>
            </div>

            <!-- 청소 완료 접수 승인 목록 -->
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
                                int rId = app.getReportId();
                                String currentStatus = reportStatusMap.get(rId);
                                boolean isDone = "해결완료".equals(currentStatus) || "청소완료".equals(currentStatus);
                        %>
                            <tr>
                                <td><%= app.getApplicationsNo() %></td>
                                <td class="target-col">
                                	<!-- 누르면 신고글 위치로 이동. -->
                                    <a href="./report_detail.jsp?report_id=<%= rId %>">
                                        #<%= rId %> <%= app.getReportTitle() %>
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
                                    <% if (isDone) { %>
                                        <span class="badge-type" style="background-color:#d1fae5; color:#065f46; font-weight:bold;">
                                            해결완료
                                        </span>
                                    <% } else { %>
                                        <button type="button" class="btn-small" 
                                                style="border:none; cursor:pointer;"
                                                onclick="confirmComplete(<%= rId %>)">
                                            해결 완료
                                        </button>
                                    <% } %>
                                </td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>
            </div>

            <!-- 전체 신고 내역 -->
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
                                String st = (item.getStatus() != null) ? item.getStatus() : "접수대기";
                                boolean isDone = "해결완료".equals(st) || "청소완료".equals(st);
                        %>
                            <tr>
                                <td><%= item.getReport_Id() %></td>
                                <td>
                                    <span class="badge-type" style="<%= isDone ? "background-color:#d1fae5; color:#065f46; font-weight:bold;" : "" %>">
                                        <%= st %>
                                    </span>
                                </td>
                                <td class="title-col">
                                    <a href="./report_detail.jsp?report_id=<%= item.getReport_Id() %>">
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