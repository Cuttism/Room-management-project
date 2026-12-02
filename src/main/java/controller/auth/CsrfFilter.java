package controller.auth;

import java.io.IOException;
import java.util.logging.Logger;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.CsrfUtil;

/**
 * Synchronizer-token CSRF protection filter.
 * Ensures a per-session CSRF token exists for rendered pages and validates it on state-changing HTTP requests.
 */
@WebFilter(filterName = "CsrfFilter", urlPatterns = {"/*"})
public class CsrfFilter implements Filter {
    private static final Logger LOGGER = Logger.getLogger(CsrfFilter.class.getName());

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String path = req.getServletPath();
        if (isStaticResource(path)) {
            chain.doFilter(request, response);
            return;
        }

        String method = req.getMethod();
        if ("GET".equalsIgnoreCase(method) || "HEAD".equalsIgnoreCase(method) || "OPTIONS".equalsIgnoreCase(method)) {
            ensureToken(req.getSession(true));
            chain.doFilter(request, response);
            return;
        }

        // Validate token for POST, PUT, DELETE, PATCH
        HttpSession session = req.getSession(false);
        String expectedToken = (session != null) ? (String) session.getAttribute(CsrfUtil.SESSION_ATTR) : null;

        String providedToken = req.getParameter(CsrfUtil.PARAM_NAME);
        if (providedToken == null || providedToken.isEmpty()) {
            providedToken = req.getHeader(CsrfUtil.HEADER_NAME);
        }

        if (!CsrfUtil.isValidToken(expectedToken, providedToken)) {
            LOGGER.warning("Blocked request with invalid or missing CSRF token: " + method + " " + req.getRequestURI());
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        chain.doFilter(request, response);
    }

    private void ensureToken(HttpSession session) {
        if (session.getAttribute(CsrfUtil.SESSION_ATTR) == null) {
            session.setAttribute(CsrfUtil.SESSION_ATTR, CsrfUtil.generateToken());
        }
    }

    private boolean isStaticResource(String path) {
        if (path == null) {
            return false;
        }
        String lower = path.toLowerCase();
        return lower.startsWith("/uploads/")
                || lower.startsWith("/assets/")
                || lower.endsWith(".css")
                || lower.endsWith(".js")
                || lower.endsWith(".png")
                || lower.endsWith(".jpg")
                || lower.endsWith(".jpeg")
                || lower.endsWith(".webp")
                || lower.endsWith(".gif")
                || lower.endsWith(".svg")
                || lower.endsWith(".ico")
                || lower.endsWith(".woff")
                || lower.endsWith(".woff2");
    }
}
