package javafile;

public class ApplicationDTO {
    private int applicationsNo;
    private String memberId;
    private String title;
    private String content;
    private int reportId;
    private String reportTitle; // JOIN으로 가져올 원본 신고글 제목
    private String regDate;
    private String ReportStatus;

    public ApplicationDTO() {}

    public ApplicationDTO(int applicationsNo, String memberId, String title, String content, int reportId,
			String reportTitle, String regDate) {
		super();
		this.applicationsNo = applicationsNo;
		this.memberId = memberId;
		this.title = title;
		this.content = content;
		this.reportId = reportId;
		this.reportTitle = reportTitle;
		this.regDate = regDate;
	}

	public int getApplicationsNo() { return applicationsNo; }
    public void setApplicationsNo(int applicationsNo) { this.applicationsNo = applicationsNo; }

    public String getMemberId() { return memberId; }
    public void setMemberId(String memberId) { this.memberId = memberId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public int getReportId() { return reportId; }
    public void setReportId(int reportId) { this.reportId = reportId; }

    public String getReportTitle() { return reportTitle; }
    public void setReportTitle(String reportTitle) { this.reportTitle = reportTitle; }

    public String getRegDate() { return regDate; }
    public void setRegDate(String regDate) { this.regDate = regDate; }
    
    public String getReportStatus() { return ReportStatus; }
    public void setReportStatus(String ReportStatus) { this.ReportStatus = ReportStatus; }
}