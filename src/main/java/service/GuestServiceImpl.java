package service;

import dal.InvoiceDAO;
import dal.RoomDAO;
import dal.UserDAO;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.List;
import java.util.stream.Collectors;
import model.Room;
import model.RoomImage;
import model.ServiceRate;
import model.User;

/**
 * Implementation of GuestService handling room browsing, filtering, appointment booking, and registration.
 */
public class GuestServiceImpl implements GuestService {
    private final RoomDAO roomDAO = new RoomDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    public List<Room> getAvailableRooms() {
        return roomDAO.getRoomsByStatus("AVAILABLE");
    }

    @Override
    public List<Room> getAllRooms() {
        return roomDAO.getAllRooms();
    }

    @Override
    public List<Room> searchAvailableRooms(String keyword, String floorFilter, String maxPriceStr, String minAreaStr) {
        List<Room> availableRooms = roomDAO.getRoomsByStatus("AVAILABLE");

        if (keyword != null && !keyword.trim().isEmpty()) {
            String kw = keyword.toLowerCase().trim();
            availableRooms = availableRooms.stream()
                .filter(r -> (r.getAmenities() != null && r.getAmenities().toLowerCase().contains(kw))
                          || (r.getDescription() != null && r.getDescription().toLowerCase().contains(kw))
                          || (r.getRoomNumber() != null && r.getRoomNumber().toLowerCase().contains(kw)))
                .collect(Collectors.toList());
        }

        if (floorFilter != null && !floorFilter.trim().isEmpty()) {
            String prefix = "P" + floorFilter.trim();
            availableRooms = availableRooms.stream()
                .filter(r -> r.getRoomNumber() != null && r.getRoomNumber().toUpperCase().startsWith(prefix.toUpperCase()))
                .collect(Collectors.toList());
        }

        if (maxPriceStr != null && !maxPriceStr.trim().isEmpty()) {
            try {
                BigDecimal maxPrice = new BigDecimal(maxPriceStr.trim());
                availableRooms = availableRooms.stream()
                    .filter(r -> r.getBasePrice() != null && r.getBasePrice().compareTo(maxPrice) <= 0)
                    .collect(Collectors.toList());
            } catch (Exception ignored) {
            }
        }

        if (minAreaStr != null && !minAreaStr.trim().isEmpty()) {
            try {
                int minArea = Integer.parseInt(minAreaStr.trim());
                availableRooms = availableRooms.stream()
                    .filter(r -> r.getArea() >= minArea)
                    .collect(Collectors.toList());
            } catch (Exception ignored) {
            }
        }

        return availableRooms;
    }

    @Override
    public Room getRoomById(int roomId) {
        return roomDAO.getRoomById(roomId);
    }

    @Override
    public List<RoomImage> getImagesByRoomId(int roomId) {
        return roomDAO.getImagesByRoomId(roomId);
    }

    @Override
    public ServiceRate getServiceRates() {
        return invoiceDAO.getServiceRates();
    }

    @Override
    public int bookRoomAppointment(int roomId, String guestName, String guestPhone, Date visitDate) {
        return roomDAO.insertAppointment(roomId, guestName, guestPhone, visitDate);
    }

    @Override
    public User getUserByEmail(String email) {
        return userDAO.getUserByEmail(email);
    }

    @Override
    public User getUserByPhone(String phone) {
        return userDAO.getUserByPhone(phone);
    }

    @Override
    public int registerCustomer(String fullName, String phone, String email, String password) {
        return userDAO.insertCustomer(fullName, phone, email, password);
    }
}
