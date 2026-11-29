package controller.customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.Contract;
import model.Invoice;
import model.MaintenanceTicket;
import model.User;
import service.CustomerService;
import service.CustomerServiceImpl;

/**
 * Controller for Customer module: Dashboard (Active Contract), Invoices, Payment & Webhook, and Tickets.
 */
@WebServlet(name = "CustomerPortalServlet", urlPatterns = {
    "/customer/contract",
    "/customer/invoices",
    "/customer/invoices/*",
    "/customer/tickets",
    "/customer/tickets/*",
    "/api/payment/webhook"
})
public class CustomerPortalServlet extends HttpServlet {
    private final CustomerService customerService = new CustomerServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        String pathInfo = req.getPathInfo();
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?msg=auth_required");
            return;
        }

        switch (servletPath) {
            case "/customer/contract":
                Contract myContract = customerService.getActiveContractByUserId(currentUser.getUserId());
                if (myContract != null && myContract.getStartDate() != null && myContract.getEndDate() != null) {
                    java.time.LocalDate start = myContract.getStartDate().toLocalDate();
                    java.time.LocalDate end = myContract.getEndDate().toLocalDate();
                    java.time.LocalDate today = java.time.LocalDate.now();
                    long totalDays = Math.max(1, java.time.temporal.ChronoUnit.DAYS.between(start, end));
                    long elapsedDays = Math.max(0, Math.min(totalDays, java.time.temporal.ChronoUnit.DAYS.between(start, today)));
                    long remainingDays = Math.max(0, java.time.temporal.ChronoUnit.DAYS.between(today, end));
                    int progressPct = (int) Math.min(100, Math.max(0, (elapsedDays * 100) / totalDays));
                    req.setAttribute("remainingDays", remainingDays);
                    req.setAttribute("progressPct", progressPct);
                }

                // Summarize tenant's invoices and open tickets for dashboard overview
                List<Invoice> myDashInvoices = customerService.getInvoicesByUserId(currentUser.getUserId());
                Invoice currentUnpaidInvoice = null;
                Invoice latestTenantInvoice = null;
                int unpaidCount = 0;
                for (Invoice inv : myDashInvoices) {
                    if (latestTenantInvoice == null) {
                        latestTenantInvoice = inv;
                    }
                    if (!"PAID".equalsIgnoreCase(inv.getPaymentStatus())) {
                        unpaidCount++;
                        if (currentUnpaidInvoice == null) {
                            currentUnpaidInvoice = inv;
                        }
                    }
                }
                int openTicketCount = 0;
                for (MaintenanceTicket t : customerService.getTicketsByUserId(currentUser.getUserId())) {
                    if ("OPEN".equalsIgnoreCase(t.getStatus()) || "IN_PROGRESS".equalsIgnoreCase(t.getStatus())) {
                        openTicketCount++;
                    }
                }

                req.setAttribute("contract", myContract);
                req.setAttribute("rates", customerService.getServiceRates());
                req.setAttribute("latestInvoice", latestTenantInvoice);
                req.setAttribute("currentUnpaidInvoice", currentUnpaidInvoice);
                req.setAttribute("unpaidCount", unpaidCount);
                req.setAttribute("openTicketCount", openTicketCount);
                req.getRequestDispatcher("/WEB-INF/views/customer/dashboard.jsp").forward(req, resp);
                break;

            case "/customer/invoices":
                List<Invoice> myInvoices = customerService.getInvoicesByUserId(currentUser.getUserId());

                // Handle GET /customer/invoices/{id} for single invoice detail view with IDOR verification
                if (pathInfo != null && pathInfo.length() > 1) {
                    try {
                        int detailId = Integer.parseInt(pathInfo.substring(1));
                        Invoice selectedInvoice = customerService.getInvoiceByIdForUser(detailId, currentUser.getUserId());
                        if (selectedInvoice != null) {
                            req.setAttribute("selectedInvoice", selectedInvoice);
                        } else {
                            req.setAttribute("errorMessage", "Không tìm thấy hóa đơn #" + detailId + " hoặc bạn không có quyền xem hóa đơn này!");
                        }
                    } catch (NumberFormatException e) {
                        req.setAttribute("errorMessage", "Mã hóa đơn truy vấn không hợp lệ!");
                    }
                }

                req.setAttribute("invoices", myInvoices);
                req.setAttribute("rates", customerService.getServiceRates());
                req.getRequestDispatcher("/WEB-INF/views/customer/invoices.jsp").forward(req, resp);
                break;

            case "/customer/tickets":
                List<MaintenanceTicket> myTickets = customerService.getTicketsByUserId(currentUser.getUserId());
                req.setAttribute("tickets", myTickets);
                req.setAttribute("activeContract", customerService.getActiveContractByUserId(currentUser.getUserId()));
                req.getRequestDispatcher("/WEB-INF/views/customer/tickets.jsp").forward(req, resp);
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/guest/rooms");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String servletPath = req.getServletPath();
        String pathInfo = req.getPathInfo();

        // Automated Payment Gateway Webhook Callback: POST /api/payment/webhook
        if ("/api/payment/webhook".equals(servletPath)) {
            int invoiceId = 0;
            try {
                invoiceId = Integer.parseInt(req.getParameter("invoiceId"));
            } catch (Exception ignored) {
            }
            String paymentMethod = req.getParameter("paymentMethod");
            if (invoiceId > 0 && customerService.completeWebhookPayment(invoiceId, paymentMethod)) {
                resp.sendRedirect(req.getContextPath() + "/customer/invoices?msg=WebhookPaid");
            } else {
                resp.sendRedirect(req.getContextPath() + "/customer/invoices?error=PaymentFailed");
            }
            return;
        }

        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?msg=auth_required");
            return;
        }

        // 1. Create a new maintenance ticket: POST /customer/tickets
        if ("/customer/tickets".equals(servletPath) && (pathInfo == null || "/".equals(pathInfo))) {
            Contract activeContract = customerService.getActiveContractByUserId(currentUser.getUserId());
            if (activeContract == null) {
                resp.sendRedirect(req.getContextPath() + "/customer/tickets?error=NoActiveContract");
                return;
            }

            String title = req.getParameter("title");
            String priority = req.getParameter("priority");
            String description = req.getParameter("description");

            if (title == null || title.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/customer/tickets?error=InvalidInput");
                return;
            }

            int ticketId = customerService.createMaintenanceTicket(
                activeContract.getRoomId(),
                currentUser.getUserId(),
                title.trim(),
                description != null ? description.trim() : "",
                priority
            );

            if (ticketId > 0) {
                resp.sendRedirect(req.getContextPath() + "/customer/tickets?msg=TicketCreated");
            } else {
                resp.sendRedirect(req.getContextPath() + "/customer/tickets?error=CreateFailed");
            }
            return;
        }

        // 2. Cancel a maintenance ticket: POST /customer/tickets/{id}/cancel
        if ("/customer/tickets".equals(servletPath) && pathInfo != null && pathInfo.endsWith("/cancel")) {
            int ticketId = extractIdFromPathInfo(pathInfo, "/cancel");
            if (ticketId > 0 && customerService.cancelMaintenanceTicket(ticketId, currentUser.getUserId())) {
                resp.sendRedirect(req.getContextPath() + "/customer/tickets?msg=TicketCancelled");
            } else {
                resp.sendRedirect(req.getContextPath() + "/customer/tickets?error=CancelFailed");
            }
            return;
        }

        // 3. Pay an invoice via VietQR / VNPay / MoMo: POST /customer/invoices/{id}/pay
        if ("/customer/invoices".equals(servletPath) && pathInfo != null && pathInfo.endsWith("/pay")) {
            int invoiceId = extractIdFromPathInfo(pathInfo, "/pay");
            String paymentMethod = req.getParameter("paymentMethod");
            boolean autoWebhook = "true".equalsIgnoreCase(req.getParameter("autoWebhook"));

            if (invoiceId > 0 && customerService.initiateInvoicePayment(invoiceId, currentUser.getUserId(), paymentMethod)) {
                if (autoWebhook) {
                    customerService.completeWebhookPayment(invoiceId, paymentMethod);
                    resp.sendRedirect(req.getContextPath() + "/customer/invoices?msg=WebhookPaid");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/customer/invoices?msg=PaymentInitiated");
                }
            } else {
                resp.sendRedirect(req.getContextPath() + "/customer/invoices?error=PaymentFailed");
            }
            return;
        }

        resp.sendRedirect(req.getContextPath() + "/customer/contract");
    }

    private int extractIdFromPathInfo(String pathInfo, String suffix) {
        try {
            String raw = pathInfo.substring(0, pathInfo.length() - suffix.length());
            if (raw.startsWith("/")) {
                raw = raw.substring(1);
            }
            return Integer.parseInt(raw);
        } catch (Exception e) {
            return -1;
        }
    }
}
