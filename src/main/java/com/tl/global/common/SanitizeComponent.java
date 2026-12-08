package com.tl.global.common;

import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.safety.Safelist;
import org.springframework.stereotype.Component;

/**
 * 사용자 입력값 소독
 */
@Component
public class SanitizeComponent {

	/**
	 * Summernote 입력값 소독
	 * 
	 * HTML 입력 필드에 포함된 악성 스크립트 및 비허용 태그 제거
	 * Summernote에서 사용하는 허용 태그만 통과
	 */
	private static final Safelist POLICY = Safelist.relaxed()
		    .removeProtocols("img", "src", "http", "https")
		    .addProtocols("a", "href", "http", "https")
		    .addAttributes("a", "target")
		    .addEnforcedAttribute("a", "rel", "noopener noreferrer")
		    .addTags("s", "u", "font")
		    .addAttributes("font", "color")
		    .addAttributes("u", "style")
		    .addAttributes("p", "style")
		    .addAttributes("span", "style")
		    .addAttributes("div", "style")
		    .addAttributes(":all", "class");

	public String summernote(String rawHtml) {
		
		// 빈 문자열 또는 null인 경우 빈 문자열 반환
		if (rawHtml == null || rawHtml.isBlank())
			return "";

		String cleaned = Jsoup.clean(rawHtml, "/", POLICY.preserveRelativeLinks(true));
		
		// data: URI 이미지 제거 필터
		Document doc = Jsoup.parse(cleaned);
		doc.select("img[src~=(?i)^data:]").remove();

		return doc.body().html();
	}
	
	/**
	 * 검색어 소독
	 * 
	 * 클라이언트에서 DB로 LIKE문법을 사용하는 조회를 할 때 사용
	 * 
	 * 1. trim()
	 * 2. 최대 길이 제한 - 과도한 길이의 쿼리스트링으로 인한 DB 부하 방지
	 * 3. LIKE예약어(%,_) 이스케이프
	 * 
	 * @param 검색 문자열
	 * @param 최대 허용 길이(정규식 저장소에서 얻어냄)
	 * @return 소독된 문자열
	 */
	public String searchWord(String searchWord, int maxLength) {
		
		// null인 경우 반환
		if (searchWord == null) return null;

		// trim()
		searchWord = searchWord.trim();

		// 최대 길이 초과 시 절단
		if (searchWord.length() > maxLength)
			searchWord = searchWord.substring(0, maxLength);

		// 이스케이프 문자 : '/'
		searchWord = searchWord
				.replace("/", "//")
				.replace("%", "/%")
				.replace("_", "/_");

		return searchWord;
	}
	
	
	/**
	 * 검색어 소독
	 * 
	 * 클라이언트에서 DB로 LIKE문법을 사용하지 않는 조회를 할 때 사용
	 * 
	 * 1. trim()
	 * 2. 최대 길이 제한
	 * 
	 * @param 검색 문자열
	 * @param 최대 허용 길이(정규식 저장소에서 얻어냄)
	 * @return 소독된 문자열
	 */
	public String searchWordNotLike(String searchWord, int maxLength) {
		
		// null인 경우 반환
		if (searchWord == null) return null;
		
		// trim()
		searchWord = searchWord.trim();
		
		// 최대 길이 초과 시 절단
		if (searchWord.length() > maxLength)
			searchWord = searchWord.substring(0, maxLength);
		
		return searchWord;
	}
}
