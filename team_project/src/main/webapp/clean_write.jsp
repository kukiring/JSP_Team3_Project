<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>해안 쓰레기 청소 완료 접수</title>
<%@ include file="./config.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");
    String loginUserId = (String) session.getAttribute("id");
    String loginUserName = (String) session.getAttribute("name");
    
    if(loginUserId == null){
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + request.getContextPath() + "/login.jsp';");
        out.println("</script>");
        return;
    }

    // 신고 상세페이지에서 넘어온 report_id 받기 (예: clean_write.jsp?report_id=15)
    String reportIdParam = request.getParameter("report_id");
    String reportTitle = "";

    // report_id가 넘어왔다면 해당 신고글의 제목만 DB에서 조회
    if (reportIdParam != null && !reportIdParam.trim().isEmpty()) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            conn = DriverManager.getConnection(url, user, pw);
            String sql = "SELECT title FROM report WHERE report_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, Integer.parseInt(reportIdParam));
            rs = pstmt.executeQuery();
            if (rs.next()) {
                reportTitle = rs.getString("title");
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) {}
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }
%>

<!-- 지도 없는 1단 전용 CSS 연결 -->
<link rel="stylesheet" href="./stylefile/c_write.css"> 

<script>
    function validateCleanForm() {
        var reportId = document.getElementById('report_id').value.trim();
        var title = document.getElementById('title').value.trim();
        var content = document.getElementById('content').value.trim();
        var file1 = document.getElementsByName('uploadFile1')[0].value;

        if (reportId === '') {
            alert('대상 신고 번호가 없습니다. 신고 게시글을 통해 접수해 주세요.');
            return false;
        }
        if (title === '') {
            alert('청소 완료 제목을 입력해 주세요.');
            document.getElementById('title').focus();
            return false;
        }
        if (file1 === '') {
            alert('청소 완료 인증 사진을 최소 1장 첨부해 주세요.');
            return false;
        }
        if (content === '') {
            alert('청소 상세 내용을 입력해 주세요.');
            document.getElementById('content').focus();
            return false;
        }
        return true;
    }
</script>
</head>
<body>
    <div class="page-wrapper">
        <%@ include file="/header.jsp" %>

        <div class="clean-container">
            <div class="form-area">
                <h2>해안 쓰레기 청소 완료 접수</h2>
                <p class="sub-desc">신고된 구역의 쓰레기 수거를 완료한 후 인증 사진과 내용을 등록해 주세요.</p>
                
                <form action="./clean_write_process.jsp" method="post" enctype="multipart/form-data" onsubmit="return validateCleanForm();">
                
                    <div class="form-group">
                        <label for="report_id">대상 신고 번호</label>
                        <input type="number" id="report_id" name="report_id" 
                               value="<%= (reportIdParam != null) ? reportIdParam : "" %>" 
                               <%= (reportIdParam != null) ? "readonly" : "placeholder='해결한 신고 번호를 입력하세요'" %> required>
                        <% if (!reportTitle.isEmpty()) { %>
                            <div class="report-badge">
                                대상 신고글: <strong><%= reportTitle %></strong>
                            </div>
                        <% } %>
                    </div>

                    <div class="form-row">
                        <div class="form-group half">
                            <label for="name">작업자(신청자) 이름</label>
                            <input type="text" id="name" name="name" value="<%= loginUserName %>" readonly>
                        </div>
                        <div class="form-group half">
                            <label for="member_id_view">신청자 아이디</label>
                            <input type="text" id="member_id_view" value="<%= loginUserId %>" readonly>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="title">접수 제목</label>
                        <input type="text" id="title" name="title" 
                               value="<%= !reportTitle.isEmpty() ? "[청소완료] " + reportTitle : "" %>"
                               placeholder="예: 속초 해수욕장 스티로폼 수거 완료했습니다" required>
                    </div>

                    <!-- 청소 인증 사진 최대 5개 -->
                    <div class="form-group" id="fileBox">
                        <label>청소 완료 인증 사진 <span class="hint">(최대 5장, 1장 필수)</span></label>
                        <div class="file-inputs">
                            <input type="file" name="uploadFile1" accept="image/*">
                            <input type="file" name="uploadFile2" accept="image/*" style="display:none">
                            <input type="file" name="uploadFile3" accept="image/*" style="display:none">
                            <input type="file" name="uploadFile4" accept="image/*" style="display:none">
                            <input type="file" name="uploadFile5" accept="image/*" style="display:none">
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="content">청소 상세 내용</label>
                        <textarea id="content" name="content" placeholder="수거한 쓰레기의 양, 처리 방법, 현장 상태 등을 상세히 적어주세요."></textarea>
                    </div>

                    <div class="btn-group">
                        <button type="submit" class="btn-submit">청소 완료 접수하기</button>
                        <button type="button" class="btn-reset" onclick="history.back();">취소 / 돌아가기</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script>
        // 사진파일 input태그 순차 노출 스크립트
        const files = document.querySelectorAll('#fileBox input[type="file"]');
        files.forEach((el, i) => {
            el.onchange = () => {
                if (files[i + 1] && el.files.length) {
                    files[i + 1].style.display = 'block';
                }
            };
        });
        

     </script>

</body>
</html>