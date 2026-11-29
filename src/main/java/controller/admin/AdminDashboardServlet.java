package controller.admin;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Invoice;
import service.AdminService;

/**
 * Controller for Admin Dashboard (KPIs, 6-month Revenue Chart, Recent Invoices).
 */
@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard", "/admin", "/admin/appointments/status"})
public class AdminDashboardServlet extends HttpServlet {
    private final AdminService adminService = new AdminService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        LocalDate now = LocalDate.now();
        int month = now.getMonthValue();
        int year = now.getYear();

        // 1. Get KPI numbers
        Map<String, Object> kpis = adminService.getDashboardKPIs(month, year);
        req.setAttribute("kpis", kpis);
        req.setAttribute("currentMonth", month);
        req.setAttribute("currentYear", year);

        // 2. Get Revenue for last 6 months for chart
        Map<String, BigDecimal> revenueStats = adminService.getRevenueLast6Months();
        req.setAttribute("revenueStats", revenueStats);

        // 3. Get recent invoices, pending verification invoices & unpaid invoices for Urgent Actions list
        List<Invoice> allInvoices = adminService.getAllInvoices();
        List<Invoice> pendingInvoices = new java.util.ArrayList<>();
        List<Invoice> unpaidInvoices = new java.util.ArrayList<>();
        for (Invoice inv : allInvoices) {
            if ("PENDING".equalsIgnoreCase(inv.getPaymentStatus())) {
                pendingInvoices.add(inv);
            } else if ("UNPAID".equalsIgnoreCase(inv.getPaymentStatus())) {
                unpaidInvoices.add(inv);
            }
        }
        req.setAttribute("pendingInvoices", pendingInvoices);
        req.setAttribute("unpaidInvoices", unpaidInvoices);

        // 4. Get urgent open maintenance tickets for Urgent Actions list (Section 9.6)
        List<model.MaintenanceTicket> urgentTickets = new java.util.ArrayList<>();
        for (model.MaintenanceTicket t : adminService.getAllTickets()) {
            if ("OPEN".equalsIgnoreCase(t.getStatus()) || "IN_PROGRESS".equalsIgnoreCase(t.getStatus())) {
                urgentTickets.add(t);
            }
        }
        req.setAttribute("urgentTickets", urgentTickets);

        // 4. Get pending / waiting room viewing appointments & full appointment history
        req.setAttribute("appointments", adminService.getActiveAppointments());
        req.setAttribute("allAppointments", adminService.getAllAppointments());

        List<Invoice> recentInvoices = allInvoices.size() > 6 ? allInvoices.subList(0, 6) : allInvoices;
        req.setAttribute("recentInvoices", recentInvoices);

        req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String apptIdStr = req.getParameter("appointmentId");
        String status = req.getParameter("status");
        String fromTab = req.getParameter("fromTab");
        try {
            int appointmentId = Integer.parseInt(apptIdStr);
            if (appointmentId > 0 && status != null) {
                adminService.updateAppointmentStatus(appointmentId, status);
            }
        } catch (Exception ignored) {
        }
        if ("appointments".equals(fromTab)) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=appointments&msg=AppointmentUpdated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=AppointmentUpdated");
        }
    }
}
