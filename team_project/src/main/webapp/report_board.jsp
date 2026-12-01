<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="javafile.Report" %>
<%@ include file="./config.jsp" %>

<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    // 처리 상태(접수 대기 / 접수 완료 / 청소준비 중 / 해결완료)에 맞는 CSS 클래스
    private String statusClass(String status) {
        String s = (status == null) ? "" : status.replace(" ", "");
        if ("해결완료".equals(s)) return "status-done";   // 초록색
        if ("청소준비중".equals(s)) return "status-ing";  // 파란색
        if ("접수완료".equals(s)) return "status-apply";  // 연한 하늘색
        return "status-wait";                             // 접수 대기 : 회색
    }
%>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. 로그인 상태 확인
    String id = (String) session.getAttribute("id");
    String role = (String) session.getAttribute("role");

    if (id == null) {
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }

    String uploadPath = "/write_image_uploadfile/";

    // 2. 요청 파라미터 처리
    final int PAGE_SIZE = 10;

    int currentPage = 1;
    try { currentPage = Integer.parseInt(request.getParameter("page")); } catch (Exception e) { currentPage = 1; }
    if (currentPage < 1) currentPage = 1;

    int detailId = 0;
    try { detailId = Integer.parseInt(request.getParameter("report_id")); } catch (Exception e) { detailId = 0; }

    // 3. DB 조회
    List<Report> boardList = new ArrayList<>();
    List<String> imageList = new ArrayList<>();
    Report detail = null;
    String detailWasteType = "";
    int totalCount = 0;
    int totalPages = 1;
    boolean dbError = false;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");

        try (Connection conn = DriverManager.getConnection(url, user, pw)) {

            if (detailId > 0) {
                String detailSql = "SELECT report_id, member_id, title, waste_type, latitude, longitude, content, status, "
                                 + "TO_CHAR(reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date "
                                 + "FROM report WHERE report_id = ?";

                try (PreparedStatement pstmt = conn.prepareStatement(detailSql)) {
                    pstmt.setInt(1, detailId);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (rs.next()) {
                            detail = new Report(
                                rs.getInt("report_id"),
                                rs.getString("member_id"),
                                rs.getString("title"),
                                rs.getString("content"),
                                rs.getString("latitude"),
                                rs.getString("longitude"),
                                rs.getString("status"),
                                rs.getString("reg_date")
                            );
                            detail.setMember_Id(rs.getString("member_id"));
                            detailWasteType = rs.getString("waste_type");
                        }
                    }
                }

                if (detail != null) {
                    String imgSql = "SELECT file_name FROM image_file "
                                  + "WHERE report_id = ? ORDER BY file_id ASC";
                    try (PreparedStatement imgPstmt = conn.prepareStatement(imgSql)) {
                        imgPstmt.setInt(1, detailId);
                        try (ResultSet imgRs = imgPstmt.executeQuery()) {
                            while (imgRs.next()) {
                                String fileName = imgRs.getString("file_name");
                                if (fileName != null && !fileName.trim().isEmpty()) {
                                    imageList.add(fileName);
                                }
                            }
                        }
                    }
                }

            } else {
                try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM report");
                     ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) totalCount = rs.getInt(1);
                }
                totalPages = Math.max(1, (int) Math.ceil((double) totalCount / PAGE_SIZE));
                if (currentPage > totalPages) currentPage = totalPages;

                String listSql = "SELECT report_id, member_id, title, status, "
                               + "TO_CHAR(reg_date, 'YYYY-MM-DD') AS reg_date "
                               + "FROM report ORDER BY report_id DESC "
                               + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

                try (PreparedStatement pstmt = conn.prepareStatement(listSql)) {
                    pstmt.setInt(1, (currentPage - 1) * PAGE_SIZE);
                    pstmt.setInt(2, PAGE_SIZE);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        while (rs.next()) {
                            Report item = new Report(
                                rs.getInt("report_id"),
                                rs.getString("member_id"),
                                rs.getString("title"),
                                null,
                                null,
                                null,
                                rs.getString("status"),
                                rs.getString("reg_date")
                            );
                            item.setMember_Id(rs.getString("member_id"));
                            boardList.add(item);
                        }
                    }
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        dbError = true;
    }

    // 상세보기 지도에 표시할 좌표 (공백 제거 후 파싱)
    boolean hasCoord = false;
    double mapLat = 0;
    double mapLng = 0;
    if (detail != null && detail.getLatitude() != null && detail.getLongitude() != null) {
        try {
            mapLat = Double.parseDouble(detail.getLatitude().trim());
            mapLng = Double.parseDouble(detail.getLongitude().trim());
            if (mapLat != 0 && mapLng != 0) {
                hasCoord = true;
            }
        } catch (Exception e) {
            hasCoord = false;
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>신고 게시판</title>
<% if (hasCoord) { %>
<script type="text/javascript" src="//dapi.kakao.com/v2/maps/sdk.js?appkey=<%= KAKAO_API_KEY %>"></script>
<% } %>
<link rel="stylesheet" href="./stylefile/list.css?v=3">
</head>
<body>
<%@ include file="/header.jsp" %>

<div class="board-wrap">

<% if (detailId > 0) { %>
    <%-- ======================= 상세보기 ======================= --%>
    <% if (dbError) { %>
        <div class="board-empty">데이터를 불러오지 못했습니다. DB 연결(config.jsp)을 확인해 주세요.</div>
    <% } else if (detail == null) { %>
        <div class="board-empty">존재하지 않는 신고입니다.</div>
    <% } else { %>
        <div class="detail-box">
            <div class="detail-title"><%= esc(detail.getTitle()) %></div>

            <div class="detail-meta">
                <div class="label">작성자</div>
                <div>
                    <%= esc(detail.getMember_Id()) %>
                    <% if (id.equals(detail.getMember_Id())) { %><span class="badge-mine">내 글</span><% } %>
                </div>
                <div class="label">쓰레기 유형</div>
                <div><%= esc(detailWasteType) %></div>

                <div class="label">처리 상태</div>
                <div><span class="<%= statusClass(detail.getStatus()) %>"><%= esc(detail.getStatus()) %></span></div>
                <div class="label">작성일</div>
                <div><%= esc(detail.getReg_Date()) %></div>

                <div class="label">위치 좌표</div>
                <div class="span3">위도 <%= esc(detail.getLatitude()) %> / 경도 <%= esc(detail.getLongitude()) %></div>
            </div>

            <% if (!imageList.isEmpty()) { %>
                <div class="detail-images">
                    <% for (String imgFile : imageList) { 
                        String cleanFileName = imgFile.startsWith("/") ? imgFile.substring(1) : imgFile;
                    %>
                        <img src="<%= request.getContextPath() + uploadPath + cleanFileName %>" alt="신고 현장 사진">
                    <% } %>
                </div>
            <% } %>

            <div class="detail-content"><%= esc(detail.getContent()).replace("\r\n", "<br>").replace("\n", "<br>") %></div>
        </div>

        <div class="detail-map-title">신고 위치</div>
        <% if (hasCoord) { %>
            <div id="detail-map" style="width:100%; height:340px;"></div>
            <script>
                window.addEventListener('load', function() {
                    if (typeof kakao === 'undefined' || !kakao.maps) {
                        document.getElementById('detail-map').innerHTML =
                            '<div style="padding:20px; text-align:center; color:#888;">카카오 지도를 불러오지 못했습니다. API 키와 도메인 설정을 확인해 주세요.</div>';
                        return;
                    }
                    var pos = new kakao.maps.LatLng(<%= mapLat %>, <%= mapLng %>);
                    var map = new kakao.maps.Map(document.getElementById('detail-map'), {
                        center: pos,
                        level: 4
                    });
                    new kakao.maps.Marker({ position: pos, map: map });
                });
            </script>
        <% } else { %>
            <div style="padding:20px; border:1px solid #ddd; border-radius:4px; text-align:center; color:#888;">
                등록된 위치 좌표가 올바르지 않아 지도를 표시할 수 없습니다. (위도: <%= esc(detail.getLatitude()) %>, 경도: <%= esc(detail.getLongitude()) %>)
            </div>
        <% } %>

		<div class="detail-buttons">
            <a class="btn btn-gray" href="report_board.jsp?page=<%= currentPage %>">목록으로</a>
            <a class="btn" href="home_page.jsp">지도에서 전체 보기</a>
            <a class="btn" href="accept_process.jsp?report_id=<%= detail.getReport_Id() %>" onclick="return confirm('이 신고 건을 접수 신청하시겠습니까?');">접수 신청</a>
            <a class="btn" href="clean_write.jsp?report_id=<%= detail.getReport_Id() %>">청소 완료 접수(글쓰기)</a>
        </div>
    <% } %>

<% } else { %>
    <%-- ======================= 목록 ======================= --%>
    <div class="board-top">
        <div>
            <h2>신고 게시판</h2>
            <p class="sub">전체 <%= totalCount %>건</p>
        </div>
        <a class="btn" href="write.jsp">쓰레기 신고하기</a>
    </div>

    <table class="board-table">
        <thead>
            <tr>
                <th class="col-no">번호</th>
                <th>제목</th>
                <th class="col-writer">작성자</th>
                <th class="col-status">상태</th>
                <th class="col-date">작성일</th>
            </tr>
        </thead>
        <tbody>
        <% if (dbError) { %>
            <tr><td colspan="5" class="board-empty">데이터를 불러오지 못했습니다. DB 연결(config.jsp)을 확인해 주세요.</td></tr>
        <% } else if (boardList.isEmpty()) { %>
            <tr><td colspan="5" class="board-empty">접수된 신고 내역이 없습니다.</td></tr>
        <% } else {
               int rowNo = totalCount - (currentPage - 1) * PAGE_SIZE;
               for (Report r : boardList) { %>
            <tr>
                <td><%= rowNo-- %></td>
                <td class="col-title">
                    <a href="report_board.jsp?report_id=<%= r.getReport_Id() %>&page=<%= currentPage %>"><%= esc(r.getTitle()) %></a>
                    <% if (id.equals(r.getMember_Id())) { %><span class="badge-mine">내 글</span><% } %>
                </td>
                <td><%= esc(r.getMember_Id()) %></td>
                <td><span class="<%= statusClass(r.getStatus()) %>"><%= esc(r.getStatus()) %></span></td>
                <td><%= esc(r.getReg_Date()) %></td>
            </tr>
        <%     }
           } %>
        </tbody>
    </table>

    <%
        int blockSize = 5;
        int startPage = ((currentPage - 1) / blockSize) * blockSize + 1;
        int endPage = Math.min(startPage + blockSize - 1, totalPages);
    %>
    <div class="pagination">
        <% if (startPage > 1) { %>
            <a href="report_board.jsp?page=<%= startPage - 1 %>">&laquo;</a>
        <% } %>
        <% for (int p = startPage; p <= endPage; p++) {
               if (p == currentPage) { %>
            <span class="current"><%= p %></span>
        <%     } else { %>
            <a href="report_board.jsp?page=<%= p %>"><%= p %></a>
        <%     }
           } %>
        <% if (endPage < totalPages) { %>
            <a href="report_board.jsp?page=<%= endPage + 1 %>">&raquo;</a>
        <% } %>
    </div>
<% } %>

</div>
</body>
</html>