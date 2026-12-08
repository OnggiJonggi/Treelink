package com.tl.company;

import java.time.LocalDate;
import java.util.List;

import org.springframework.format.annotation.DateTimeFormat;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

public class BusinessNoCheckVO {
	
	@AllArgsConstructor
	@NoArgsConstructor
	@Getter
	@Setter
	@ToString
	public static class request{
		
		@NotBlank(message = "사업자등록번호를 입력해 주세요")
		@Pattern(regexp = CompanyRegexp.BUSINESS_NO_REGEXP, message = "사업자등록번호 형식이 올바르지 않습니다")
		private String businessNo;
		
		@NotBlank(message = "대표자 이름을 입력해 주세요")
		@Pattern(regexp = CompanyRegexp.REPRESENTATIVE_NAME_REGEXP, message = "대표자 이름 형식이 올바르지 않습니다")
		private String representativeName;
		
		@NotNull(message = "창립일을 입력해 주세요")
		@DateTimeFormat(pattern = "yyyy-MM-dd")
		private LocalDate createdOn;
	}
	
	@AllArgsConstructor
	@NoArgsConstructor
	@Getter
	@Builder
	@ToString
	public static class apiRequest{
	    private String b_no; // 사업자등록번호
	    private String start_dt; // 개업일자 YYYYMMDD
	    private String p_nm; // 대표자성명
	    private String p_nm2; // 대표자성명2 (선택)
	    private String b_nm; // 상호 (선택)
	    private String corp_no; // 법인등록번호 (선택)
	    private String b_sector; // 주업태명 (선택)
	    private String b_type; // 주종목명 (선택)
	}
	
    @AllArgsConstructor
    @NoArgsConstructor
    @Getter
    @ToString
    public static class apiResponseWrapper {
        private String status_code; // 응답 상태 코드
        private List<apiResponse> data; // 실제 데이터 목록
        private Integer code; // 오류 판별용
    }
    
	@AllArgsConstructor
	@NoArgsConstructor
	@Getter
	@ToString
	public static class apiResponse{
        private String b_no; // 사업자등록번호
        private String valid; // 01: 일치, 02: 불일치
        private String valid_msg; // 결과 메시지
        private String b_stt; // 사업자 상태 (계속사업자, 휴업자, 폐업자)
        private String b_stt_cd; // 상태코드 (01:계속, 02:휴업, 03:폐업)
        private String tax_type; // 과세유형
        private String end_dt; // 폐업일자
	}
}
