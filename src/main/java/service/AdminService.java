package service;

import dal.ContractDAO;
import dal.InvoiceDAO;
import dal.RoomDAO;
import dal.UserDAO;
import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Contract;
import model.Invoice;
import model.Room;
import model.ServiceRate;
import model.User;
import util.BillingCalculator;

/**
 * Service implementation handling business logic for Admin operations.
 */
public class AdminService {
    private final RoomDAO roomDAO = new RoomDAO();
    private final ContractDAO contractDAO = new ContractDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final UserDAO userDAO = new UserDAO();
    private final dal.MaintenanceTicketDAO ticketDAO = new dal.MaintenanceTicketDAO();
    private final dal.TransactionDAO transactionDAO = new dal.TransactionDAO();

    // ==========================================
    // 6. User / Customer Management & Settings
    // ==========================================
    public List<User> getAllUsers() {
        return userDAO.getAllUsers();
    }

    public User getUserById(int userId) {
        return userDAO.getUserById(userId);
    }

    public User getUserByEmail(String email) {
        return userDAO.getUserByEmail(email);
    }

    public User getUserByPhone(String phone) {
        return userDAO.getUserByPhone(phone);
    }

    public int createUser(String email, String password, String fullName, String phone, String role, boolean isActive) {
        return userDAO.insertUser(email, password, fullName, phone, role, isActive);
    }

    public boolean updateUser(int userId, String email, String fullName, String phone, String role, boolean isActive, String newPassword) {
        return userDAO.updateUser(userId, email, fullName, phone, role, isActive, newPassword);
    }

    public boolean toggleUserActive(int userId, boolean isActive) {
        return userDAO.toggleUserActive(userId, isActive);
    }

    public boolean updateServiceRates(ServiceRate rates) {
        return invoiceDAO.updateServiceRates(rates);
    }

    public List<model.Transaction> getAllTransactions() {
        return transactionDAO.getAllTransactions();
    }

    // ==========================================
    // 5. Maintenance Tickets
    // ==========================================
    public List<model.MaintenanceTicket> getAllTickets() {
        return ticketDAO.getAllTickets();
    }

    public boolean updateTicketStatus(int ticketId, String status) {
        return ticketDAO.updateTicketStatus(ticketId, status);
    }

    // ==========================================
    // 1. Room Management (CRUD)
    // ==========================================

    public List<Room> getAllRooms() {
        return roomDAO.getAllRooms();
    }

    public List<Room> getAvailableRooms() {
        return roomDAO.getRoomsByStatus("AVAILABLE");
    }

    public Room getRoomById(int roomId) {
        return roomDAO.getRoomById(roomId);
    }

    public boolean isRoomNumberExists(String roomNumber, int excludeRoomId) {
        return roomDAO.isRoomNumberExists(roomNumber, excludeRoomId);
    }

    public int createRoom(Room room, List<String> imageUrls) {
        return createRoom(room, imageUrls, "Khu A - Tầng 1");
    }

    public int createRoom(Room room, List<String> imageUrls, String region) {
        int roomId = roomDAO.insertRoom(room);
        if (roomId > 0 && imageUrls != null && !imageUrls.isEmpty()) {
            roomDAO.insertRoomImages(roomId, imageUrls, region);
        }
        return roomId;
    }

    public boolean updateRoom(Room room, List<String> newImageUrls) {
        return updateRoom(room, newImageUrls, "Khu A - Tầng 1");
    }

    public boolean updateRoom(Room room, List<String> newImageUrls, String region) {
        boolean ok = roomDAO.updateRoom(room);
        if (ok && newImageUrls != null && !newImageUrls.isEmpty()) {
            roomDAO.insertRoomImages(room.getRoomId(), newImageUrls, region);
        }
        return ok;
    }

    public List<model.RoomImage> getLibraryImages() {
        return roomDAO.getLibraryImages();
    }

    public List<model.RoomAppointment> getActiveAppointments() {
        return roomDAO.getActiveAppointments();
    }

    public List<model.RoomAppointment> getAllAppointments() {
        return roomDAO.getAllAppointments();
    }

    public boolean updateAppointmentStatus(int appointmentId, String status) {
        return roomDAO.updateAppointmentStatus(appointmentId, status);
    }

    public boolean deleteRoomImage(int imageId) {
        return roomDAO.deleteRoomImage(imageId);
    }

    public boolean softDeleteRoom(int roomId) {
        return roomDAO.softDeleteRoom(roomId);
    }

    // ==========================================
    // 2. Contract Management & Settlement
    // ==========================================

    public List<Contract> getAllContracts() {
        return contractDAO.getAllContracts();
    }

    public List<Contract> getActiveContracts() {
        return contractDAO.getActiveContracts();
    }

    public Contract getContractById(int contractId) {
        return contractDAO.getContractById(contractId);
    }

    public boolean hasActiveContractByRoomId(int roomId) {
        return contractDAO.hasActiveContractByRoomId(roomId);
    }

    public List<User> getActiveCustomers() {
        return userDAO.getActiveCustomers();
    }

    public int createContract(int roomId, int userId, Date startDate, Date endDate, BigDecimal depositAmount) {
        Contract contract = new Contract();
        contract.setRoomId(roomId);
        contract.setUserId(userId);
        contract.setStartDate(startDate);
        contract.setEndDate(endDate);
        contract.setDepositAmount(depositAmount);
        return contractDAO.createContract(contract);
    }

    /**
     * Settle & Terminate contract before/on due date:
     * Calculates pro-rated daily room fee from actualEndDate, settles with deposit amount,
     * and persists the final settlement invoice & transaction.
     */
    public Map<String, Object> calculateSettlement(Contract contract, Date actualEndDate, int finalElec, int finalWater) {
        Map<String, Object> result = new HashMap<>();

        // Base room price
        Room room = roomDAO.getRoomById(contract.getRoomId());
        BigDecimal basePrice = room != null ? room.getBasePrice() : BigDecimal.ZERO;

        LocalDate endLocal = (actualEndDate != null) ? actualEndDate.toLocalDate() : LocalDate.now();
        LocalDate contractStart = (contract.getStartDate() != null) ? contract.getStartDate().toLocalDate() : null;

        ServiceRate rates = invoiceDAO.getServiceRates();
        Invoice latestInv = invoiceDAO.getLatestInvoiceByContractId(contract.getContractId());
        int oldElec = latestInv != null ? latestInv.getNewElec() : 0;
        int oldWater = latestInv != null ? latestInv.getNewWater() : 0;

        BillingCalculator.SettlementBreakdown breakdown = BillingCalculator.calculateSettlement(
            basePrice, contract.getDepositAmount(), contractStart, endLocal,
            oldElec, finalElec, oldWater, finalWater, rates
        );

        // Persist final settlement invoice & transaction record
        int settlementInvoiceId = invoiceDAO.recordSettlementInvoice(
            contract.getContractId(),
            endLocal.getMonthValue(),
            endLocal.getYear(),
            oldElec,
            Math.max(oldElec, finalElec),
            oldWater,
            Math.max(oldWater, finalWater),
            breakdown.getTotalUsage()
        );

        result.put("occupiedDays", breakdown.getOccupiedDays());
        result.put("proRatedRoomFee", breakdown.getProRatedRoomFee());
        result.put("usedElec", breakdown.getUsedElec());
        result.put("elecFee", breakdown.getElecFee());
        result.put("usedWater", breakdown.getUsedWater());
        result.put("waterFee", breakdown.getWaterFee());
        result.put("serviceFee", breakdown.getServiceFee());
        result.put("totalUsage", breakdown.getTotalUsage());
        result.put("deposit", breakdown.getDeposit());
        result.put("refundAmount", breakdown.getRefundAmount());
        result.put("settlementInvoiceId", settlementInvoiceId);

        return result;
    }

    public boolean terminateContract(int contractId, int roomId, Date actualEndDate) {
        return contractDAO.terminateContract(contractId, roomId, actualEndDate);
    }

    // ==========================================
    // 3. Batch Utility Billing (Chốt điện nước)
    // ==========================================

    public ServiceRate getServiceRates() {
        return invoiceDAO.getServiceRates();
    }

    public Invoice getLatestInvoice(int contractId) {
        return invoiceDAO.getLatestInvoiceByContractId(contractId);
    }

    public List<Invoice> getAllInvoices() {
        return invoiceDAO.getAllInvoices();
    }

    public boolean isInvoiceExist(int contractId, int month, int year) {
        return invoiceDAO.isInvoiceExist(contractId, month, year);
    }

    public boolean createMonthlyInvoice(int contractId, int month, int year,
                                        int oldElec, int newElec, int oldWater, int newWater) {
        if (invoiceDAO.isInvoiceExist(contractId, month, year)) {
            return false; // Invoice already exists for this period
        }

        Contract contract = contractDAO.getContractById(contractId);
        if (contract == null) return false;

        Room room = roomDAO.getRoomById(contract.getRoomId());
        BigDecimal roomPrice = room != null ? room.getBasePrice() : BigDecimal.ZERO;

        ServiceRate rates = invoiceDAO.getServiceRates();
        BigDecimal totalAmount = BillingCalculator.calculateMonthlyTotal(
            roomPrice, oldElec, newElec, oldWater, newWater, rates
        );

        Invoice inv = new Invoice();
        inv.setContractId(contractId);
        inv.setBillingMonth(month);
        inv.setBillingYear(year);
        inv.setOldElec(oldElec);
        inv.setNewElec(newElec);
        inv.setOldWater(oldWater);
        inv.setNewWater(newWater);
        inv.setTotalAmount(totalAmount);
        inv.setPaymentStatus("UNPAID");

        return invoiceDAO.insertInvoice(inv) > 0;
    }

    public boolean updateInvoicePaymentStatus(int invoiceId, String status) {
        return invoiceDAO.updatePaymentStatus(invoiceId, status);
    }

    // ==========================================
    // 4. Dashboard KPIs & Revenue
    // ==========================================

    public Map<String, Object> getDashboardKPIs(int month, int year) {
        return invoiceDAO.getDashboardKPIs(month, year);
    }

    public Map<String, BigDecimal> getRevenueLast6Months() {
        return invoiceDAO.getRevenueLast6Months();
    }
}
