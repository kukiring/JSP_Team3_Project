<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="javafile.Report" %>
<%@ page import="javafile.ApplicationDTO" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>마이페이지 - 내 활동 내역</title>
<%@ include file="./config.jsp" %>
<!-- 유저페이지와 어드민페이지 공통 css파일 -->
<link rel="stylesheet" href="./stylefile/page.css">

<%
    request.setCharacterEncoding("UTF-8");
    String loginUserId = (String) session.getAttribute("id");
    String loginUserName = (String) session.getAttribute("name");

    if (loginUserId == null) {
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }

    // 기존 Report 클래스와 ApplicationDTO 리스트 선언
    List<Report> myReports = new ArrayList<Report>();
    List<ApplicationDTO> myApplications = new ArrayList<ApplicationDTO>();

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        conn = DriverManager.getConnection(url, user, pw);

        // 1. 내가 작성한 신고글 조회 (status 포함)
        String reportSql = "SELECT report_id, member_id, title, status, TO_CHAR(reg_date, 'YYYY-MM-DD') AS reg_date "
                         + "FROM report "
                         + "WHERE member_id = ? "
                         + "ORDER BY report_id DESC";
        pstmt = conn.prepareStatement(reportSql);
        pstmt.setString(1, loginUserId);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            // 기존 생성자 순서: (report_id, member_id, title, content, latitude, longitude, status, reg_date)
            // 목록에서 쓰지 않는 content, latitude, longitude는 null로 전달
				Report report = new Report();
				report.setReport_Id(rs.getInt("report_id"));
				report.setMember_Id(rs.getString("member_id"));
				report.setTitle(rs.getString("title"));
				report.setStatus(rs.getString("status"));
				report.setReg_Date(rs.getString("reg_date"));
            myReports.add(report);
        }
        rs.close();
        pstmt.close();

        // 내가 작성한 청소 완료 접수글 조회
        String appSql = "SELECT a.applications_no, a.title, a.report_id, r.title AS report_title, "
                      + "       TO_CHAR(a.reg_date, 'YYYY-MM-DD') AS reg_date "
                      + "FROM applications a "
                      + "LEFT JOIN report r ON a.report_id = r.report_id "
                      + "WHERE a.member_id = ? "
                      + "ORDER BY a.applications_no DESC";
        pstmt = conn.prepareStatement(appSql);
        pstmt.setString(1, loginUserId);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            ApplicationDTO dto = new ApplicationDTO();
            dto.setApplicationsNo(rs.getInt("applications_no"));
            dto.setTitle(rs.getString("title"));
            dto.setReportId(rs.getInt("report_id"));
            dto.setReportTitle(rs.getString("report_title"));
            dto.setRegDate(rs.getString("reg_date"));
            myApplications.add(dto);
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
	    function Delete_Account() {
	        if (confirm("정말 회원 탈퇴를 진행하시겠습니까?\n탈퇴 후 계정 및 이용 내역 복구가 어려울 수 있습니다.")) {
	            location.href = "<%= request.getContextPath() %>.jsp";
	        }
	    }
	</script>
</head>
<body>
    <div class="page-wrapper">
        <%@ include file="/header.jsp" %>

        <div class="mypage-container">
            <!-- 상단 프로필 및 활동 요약 -->
            <div class="profile-box">
                <div class="profile-info">
                    <h2><%= loginUserName %> <span>(<%= loginUserId %>)</span>님의 마이페이지</h2>
                    <p>내가 등록한 해안 쓰레기 신고 및 청소 완료 접수 내역입니다.</p>
                </div>
                <div class="summary-boxes">
                    <div class="summary-item">
                        <span class="label">나의 신고 건수</span>
                        <span class="count"><%= myReports.size() %>건</span>
                    </div>
                    <div class="summary-item">
                        <span class="label">청소 완료 접수</span>
                        <span class="count"><%= myApplications.size() %>건</span>
                    </div>
                </div>
            </div>

            <!-- 내가 작성한 신고글 목록 -->
            <div class="board-section">
                <div class="section-header">
                    <h3>내가 작성한 신고 내역</h3>
                    <a href="./write.jsp" class="btn-small">+ 새 신고 작성</a>
                </div>

                <table class="my-table">
                    <thead>
                        <tr>
                            <th width="10%">번호</th>
                            <th width="18%">처리 상태</th>
                            <th width="54%">신고 제목</th>
                            <th width="18%">작성일</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (myReports.isEmpty()) { %>
                            <tr>
                                <td colspan="4" class="empty-msg">작성한 신고 내역이 없습니다.</td>
                            </tr>
                        <% } else { 
                            for (Report item : myReports) { 
                        %>
                            <tr>
                                <td><%= item.getReport_Id() %></td>
                                <td>
                                    <span class="badge-type">
                                        <%= (item.getStatus() != null) ? item.getStatus() : "접수대기" %>
                                    </span>
                                </td>
                                <td class="title-col">
                                    <a href="./report_detail.jsp?report_id=<%= item.getReport_Id() %>">
                                        <%= item.getTitle() %>
                                    </a>
                                </td>
                                <td><%= item.getReg_Date() %></td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>
            </div>

            <!-- 내가 작성한 청소 완료 접수 목록 -->
            <div class="board-section">
                <div class="section-header">
                    <h3>내가 신청한 청소 완료 접수</h3>
                     <a href="./clean_write.jsp" class="btn-small">+ 청소 완료 접수</a>
                </div>

                <table class="my-table">
                    <thead>
                        <tr>
                            <th width="10%">접수번호</th>
                            <th width="25%">대상 신고글</th>
                            <th width="47%">접수 제목</th>
                            <th width="18%">접수일</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (myApplications.isEmpty()) { %>
                            <tr>
                                <td colspan="4" class="empty-msg">작성한 청소 완료 접수 내역이 없습니다.</td>
                            </tr>
                        <% } else { 
                            for (ApplicationDTO app : myApplications) { 
                        %>
                            <tr>
                                <td><%= app.getApplicationsNo() %></td>
                                <td class="target-col">
                                    <a href="./report_detail.jsp?report_id=<%= app.getReportId() %>">
                                        #<%= app.getReportId() %> <%= (app.getReportTitle() != null) ? app.getReportTitle() : "삭제된 신고글" %>
                                    </a>
                                </td>
                                <td class="title-col">
                                    <a href="./clean_detail.jsp?applications_no=<%= app.getApplicationsNo() %>">
                                        <%= app.getTitle() %>
                                    </a>
                                </td>
                                <td><%= app.getRegDate() %></td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>
            </div>
            <!-- 회원 탈퇴 영역 -->
            <div class="withdraw-section" style="margin-top: 24px; text-align: right;">
                <button type="button" class="btn-small btn-withdraw" onclick="Delete_Account()">
                    회원 탈퇴
                </button>
            </div>
        </div>
    </div>

</body>

</html>