package com.tl.company.eval;

public class EvalRegexp {
	private EvalRegexp() {}
	
	// 길이 상수
	public static final int REASON_MAX_LENGTH = 1000;
	public static final int ACTION_REASON_MAX_LENGTH = 100;
	
	// 정규식
	public static final String REASON = "^[ㄱ-ㅎ가-힣a-zA-Z0-9!@#$%^*()_+\\-=\\[\\]{};:,.?/~₩·\\s]{1," + REASON_MAX_LENGTH + "}$";
	public static final String ACTION_REASON = "^[ㄱ-ㅎ가-힣a-zA-Z0-9!@#$%^*()_+\\-=\\[\\]{};:,.?/~₩·\\s]{1," + ACTION_REASON_MAX_LENGTH + "}$";
}
