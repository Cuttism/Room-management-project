package service;

import dal.ContractDAO;
import dal.InvoiceDAO;
import dal.MaintenanceTicketDAO;
import dal.RoomDAO;
import java.util.ArrayList;
import java.util.List;
import model.Contract;
import model.Invoice;
import model.MaintenanceTicket;
import model.Room;
import model.ServiceRate;

/**
 * Implementation of CustomerService handling tenant contract overview, invoices, online payment & tickets.
 */
public class CustomerServiceImpl implements CustomerService {
    private final ContractDAO contractDAO = new ContractDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final MaintenanceTicketDAO ticketDAO = new MaintenanceTicketDAO();
    private final RoomDAO roomDAO = new RoomDAO();

    @Override
    public Contract getActiveContractByUserId(int userId) {
        List<Contract> activeContracts = contractDAO.getActiveContracts();
        for (Contract c : activeContracts) {
            if (c.getUserId() == userId) {
                Room fullRoom = roomDAO.getRoomById(c.getRoomId());
                if (fullRoom != null) {
                    c.setRoom(fullRoom);
                }
                return c;
            }
        }
        return null;
    }

    @Override
    public List<Invoice> getInvoicesByUserId(int userId) {
        List<Invoice> allInvoices = invoiceDAO.getAllInvoices();
        List<Invoice> myInvoices = new ArrayList<>();
        for (Invoice inv : allInvoices) {
            if (inv.getContract() != null && inv.getContract().getUserId() == userId) {
                myInvoices.add(inv);
            }
        }
        return myInvoices;
    }

    @Override
    public Invoice getInvoiceByIdForUser(int invoiceId, int userId) {
        for (Invoice inv : getInvoicesByUserId(userId)) {
            if (inv.getInvoiceId() == invoiceId) {
                return inv;
            }
        }
        return null;
    }

    @Override
    public boolean initiateInvoicePayment(int invoiceId, int userId, String paymentMethod) {
        String method = (paymentMethod != null && !paymentMethod.trim().isEmpty())
                ? paymentMethod.trim().toUpperCase()
                : "VIETQR";
        return invoiceDAO.payInvoiceByCustomer(invoiceId, userId, method);
    }

    @Override
    public boolean completeWebhookPayment(int invoiceId, String paymentMethod) {
        return invoiceDAO.updatePaymentStatus(invoiceId, "PAID");
    }

    @Override
    public List<MaintenanceTicket> getTicketsByUserId(int userId) {
        List<MaintenanceTicket> allTickets = ticketDAO.getAllTickets();
        List<MaintenanceTicket> myTickets = new ArrayList<>();
        for (MaintenanceTicket t : allTickets) {
            if (t.getUserId() == userId) {
                myTickets.add(t);
            }
        }
        return myTickets;
    }

    @Override
    public int createMaintenanceTicket(int roomId, int userId, String title, String description, String priority) {
        return ticketDAO.insertTicket(roomId, userId, title, description, priority);
    }

    @Override
    public boolean cancelMaintenanceTicket(int ticketId, int userId) {
        return ticketDAO.cancelCustomerTicket(ticketId, userId);
    }

    @Override
    public ServiceRate getServiceRates() {
        return invoiceDAO.getServiceRates();
    }
}
