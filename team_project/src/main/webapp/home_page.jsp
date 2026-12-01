<!-- feature/homepage-write branch commit -->
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="javafile.Report" %>
<%@ include file="./config.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    List<Report> r_List = new ArrayList<>();
    String sql = "SELECT * FROM report ORDER BY report_id DESC";

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        
        try (Connection conn = DriverManager.getConnection(url, user, pw);
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
            	Report report = new Report();
            	report.setReport_Id(rs.getInt("report_id"));
            	report.setTitle(rs.getString("title"));
            	report.setLatitude(rs.getString("latitude"));
            	report.setLongitude(rs.getString("longitude"));
            	report.setStatus(rs.getString("status"));

                r_List.add(report);
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>해안 쓰레기 실시간 지도</title>
<script type="text/javascript" src="//dapi.kakao.com/v2/maps/sdk.js?appkey=<%= KAKAO_API_KEY%>"></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/stylefile/main.css?v=3"> 
</head>
<body>
<div class="page">
    <%@ include file="/header.jsp" %>
    <div class="main">
        <!-- 신고 목록 -->
        <div class="sidebar">
            <h2>신고된 목록</h2>
            <hr>
            <br>
            <%
                if (r_List.isEmpty()) {
            %>
                <div class="empty_message">
                    접수된 신고 내역이 없습니다.
                </div>
            <%
                } else {
                    for (Report report : r_List) {
                        String title = report.getTitle();
                        String latitude = report.getLatitude();
                        String longitude = report.getLongitude();
                        String status = report.getStatus();
                        String cleanStatus = (status == null) ? "" : status.replace(" ", "");
            %>
                <div class="report"
                     data-lat="<%= latitude %>"
                     data-lng="<%= longitude %>"
                     data-title="<%= title %>">
                    <h4>
                        <%= title %>
                    </h4>
                    <p>
                        상태 :
                        <% if ("해결완료".equals(cleanStatus)) { %>
                            <span class="status_green">해결완료</span>
                        <% } else if ("청소준비중".equals(cleanStatus)) { %>
                            <span class="status_blue">청소준비 중</span>
                        <% } else if ("접수완료".equals(cleanStatus)) { %>
                            <span class="status_skyblue">접수 완료</span>
                        <% } else { %>
                            <span class="status_gray">접수 대기</span>
                        <% } %>
                    </p>
                </div>
            <%
                    }
                }
            %>
        </div>
        <!--오른쪽 지도 부분 -->
        <div id="map" class="map_area"></div>
    </div>
</div>

<script>
    var container = document.getElementById('map');

    var map = new kakao.maps.Map(container, {
        center: new kakao.maps.LatLng(35.117082, 129.048976),
        level: 7
    });

    var bounds = new kakao.maps.LatLngBounds();
    var reportCards = document.querySelectorAll('.report');

    reportCards.forEach(function(card) {
        var lat = Number(card.dataset.lat);
        var lng = Number(card.dataset.lng);
        var title = card.dataset.title;

        var position = new kakao.maps.LatLng(lat, lng);

        var marker = new kakao.maps.Marker({
            position: position,
            map: map
        });

        var infoContent = document.createElement('div');
        infoContent.style.padding = '8px 12px';
        infoContent.style.fontSize = '13px';
        infoContent.style.whiteSpace = 'nowrap';
        infoContent.textContent = title;

        var infowindow = new kakao.maps.InfoWindow({
            content: infoContent
        });

        kakao.maps.event.addListener(marker, 'click', function() {
            infowindow.open(map, marker);
        });

        bounds.extend(position);

        card.addEventListener('click', function() {
            map.panTo(position);
            infowindow.open(map, marker);
        });
    });

    if (!bounds.isEmpty()) {
        map.setBounds(bounds);
    }
</script>

</body>
</html>