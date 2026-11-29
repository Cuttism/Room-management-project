package controller.guest;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.Room;
import model.RoomImage;
import service.GuestService;
import service.GuestServiceImpl;

/**
 * Controller for Guest module: View available rooms, search, and view room detail.
 */
@WebServlet(name = "GuestRoomServlet", urlPatterns = {"/guest/rooms", "/guest/rooms/*", "/guest/rooms/search", "/guest/rooms/book-visit"})
public class GuestRoomServlet extends HttpServlet {
    private final GuestService guestService = new GuestServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();

        // Check if viewing room detail: /guest/rooms/{id}
        if (pathInfo != null && pathInfo.length() > 1 && !pathInfo.equals("/search")) {
            try {
                int roomId = Integer.parseInt(pathInfo.substring(1));
                Room room = guestService.getRoomById(roomId);
                if (room != null) {
                    List<RoomImage> images = guestService.getImagesByRoomId(roomId);
                    req.setAttribute("room", room);
                    req.setAttribute("images", images);
                    req.setAttribute("rates", guestService.getServiceRates());
                    req.getRequestDispatcher("/WEB-INF/views/guest/room-detail.jsp").forward(req, resp);
                    return;
                } else {
                    req.setAttribute("errorMessage", "Không tìm thấy thông tin phòng yêu cầu (Mã phòng #" + roomId + " không tồn tại)!");
                }
            } catch (Exception e) {
                req.setAttribute("errorMessage", "Mã phòng truy cập không hợp lệ!");
            }
        }

        // View list or search available rooms
        String keyword = req.getParameter("keyword");
        String maxPriceStr = req.getParameter("maxPrice");
        String floorFilter = req.getParameter("floor");
        String minAreaStr = req.getParameter("minArea");

        List<Room> availableRooms = guestService.searchAvailableRooms(keyword, floorFilter, maxPriceStr, minAreaStr);
        List<Room> allRooms = guestService.getAllRooms();

        req.setAttribute("rooms", availableRooms);
        req.setAttribute("totalBuildingRooms", allRooms.size());
        req.setAttribute("rates", guestService.getServiceRates());
        req.getRequestDispatcher("/WEB-INF/views/guest/room-list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String roomIdStr = req.getParameter("roomId");
        String guestName = req.getParameter("guestName");
        String guestPhone = req.getParameter("guestPhone");
        String visitDateStr = req.getParameter("visitDate");

        int roomId = 0;
        try {
            roomId = Integer.parseInt(roomIdStr);
        } catch (Exception ignored) {
        }

        if (roomId <= 0) {
            resp.sendRedirect(req.getContextPath() + "/guest/rooms");
            return;
        }

        if (guestName == null || guestName.trim().isEmpty()
                || guestPhone == null || !guestPhone.trim().matches("^0\\d{9}$")
                || visitDateStr == null || visitDateStr.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/guest/rooms/" + roomId + "?error=InvalidBooking");
            return;
        }

        try {
            java.sql.Date visitDate = java.sql.Date.valueOf(visitDateStr.trim());
            int apptId = guestService.bookRoomAppointment(roomId, guestName.trim(), guestPhone.trim(), visitDate);
            if (apptId > 0) {
                resp.sendRedirect(req.getContextPath() + "/guest/rooms/" + roomId + "?msg=AppointmentBooked");
            } else {
                resp.sendRedirect(req.getContextPath() + "/guest/rooms/" + roomId + "?error=BookingFailed");
            }
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/guest/rooms/" + roomId + "?error=InvalidBooking");
        }
    }
}
