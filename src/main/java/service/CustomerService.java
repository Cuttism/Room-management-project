package service;

import java.util.List;
import model.Contract;
import model.Invoice;
import model.MaintenanceTicket;
import model.ServiceRate;

/**
 * Service interface for Customer module business logic.
 */
public interface CustomerService {
    Contract getActiveContractByUserId(int userId);
    List<Invoice> getInvoicesByUserId(int userId);
    Invoice getInvoiceByIdForUser(int invoiceId, int userId);
    boolean initiateInvoicePayment(int invoiceId, int userId, String paymentMethod);
    boolean completeWebhookPayment(int invoiceId, String paymentMethod);
    List<MaintenanceTicket> getTicketsByUserId(int userId);
    int createMaintenanceTicket(int roomId, int userId, String title, String description, String priority);
    boolean cancelMaintenanceTicket(int ticketId, int userId);
    ServiceRate getServiceRates();
}
