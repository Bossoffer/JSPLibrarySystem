package com.library.filter;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;

/**
 * 统一编码过滤器：把所有请求和响应的字符集设置为 UTF-8。
 *
 * 不加这个过滤器时，表单里提交的中文（比如用户名、书名）到后台会变成乱码，
 * 因为 POST 请求默认按 ISO-8859-1 解析。在 web.xml 里映射到 /* 即可。
 */
public class EncodingFilter implements Filter {

    private String encoding = "UTF-8";

    public void init(FilterConfig config) throws ServletException {
        String param = config.getInitParameter("encoding");
        if (param != null && param.trim().length() > 0) {
            this.encoding = param.trim();
        }
    }

    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding(encoding);
        response.setCharacterEncoding(encoding);
        chain.doFilter(request, response);
    }

    public void destroy() {
        // 无需释放资源
    }
}
