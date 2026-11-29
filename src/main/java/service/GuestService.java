package service;

import java.sql.Date;
import java.util.List;
import model.Room;
import model.RoomImage;
import model.ServiceRate;
import model.User;

/**
 * Service interface for Guest module business logic.
 */
public interface GuestService {
    List<Room> getAvailableRooms();
    List<Room> getAllRooms();
    List<Room> searchAvailableRooms(String keyword, String floorFilter, String maxPriceStr, String minAreaStr);
    Room getRoomById(int roomId);
    List<RoomImage> getImagesByRoomId(int roomId);
    ServiceRate getServiceRates();
    int bookRoomAppointment(int roomId, String guestName, String guestPhone, Date visitDate);
    User getUserByEmail(String email);
    User getUserByPhone(String phone);
    int registerCustomer(String fullName, String phone, String email, String password);
}
