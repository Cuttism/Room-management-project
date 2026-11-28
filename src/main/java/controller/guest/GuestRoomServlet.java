package controller.guest;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.stream.Collectors;

import dal.RoomDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Room;
import model.RoomImage;

/**
 * Controller for Guest module: View available rooms, search, and view room detail.
 */
@WebServlet(name = "GuestRoomServlet", urlPatterns = {"/guest/rooms", "/guest/rooms/*", "/guest/rooms/search", "/guest/rooms/book-visit"})
public class GuestRoomServlet extends HttpServlet {
    private final RoomDAO roomDAO = new RoomDAO();
    private final dal.InvoiceDAO invoiceDAO = new dal.InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        String servletPath = req.getServletPath();

        // Check if viewing room detail: /guest/rooms/{id}
        if (pathInfo != null && pathInfo.length() > 1 && !pathInfo.equals("/search")) {
            try {
                int roomId = Integer.parseInt(pathInfo.substring(1));
                Room room = roomDAO.getRoomById(roomId);
                if (room != null) {
                    List<RoomImage> images = roomDAO.getImagesByRoomId(roomId);
                    req.setAttribute("room", room);
                    req.setAttribute("images", images);
                    req.setAttribute("rates", invoiceDAO.getServiceRates());
                    req.getRequestDispatcher("/WEB-INF/views/guest/room-detail.jsp").forward(req, resp);
                    return;
                }
            } catch (NumberFormatException ignored) {
            }
            resp.sendRedirect(req.getContextPath() + "/guest/rooms");
            return;
        }

        // View list or search available rooms
        List<Room> availableRooms = roomDAO.getRoomsByStatus("AVAILABLE");
        List<Room> allRooms = roomDAO.getAllRooms();

        // Filter if search parameters are present
        String keyword = req.getParameter("keyword");
        String maxPriceStr = req.getParameter("maxPrice");
        String floorFilter = req.getParameter("floor");

        if (keyword != null && !keyword.trim().isEmpty()) {
            String kw = keyword.toLowerCase().trim();
            availableRooms = availableRooms.stream()
                .filter(r -> (r.getAmenities() != null && r.getAmenities().toLowerCase().contains(kw))
                          || (r.getDescription() != null && r.getDescription().toLowerCase().contains(kw))
                          || r.getRoomNumber().toLowerCase().contains(kw))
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

        req.setAttribute("rooms", availableRooms);
        req.setAttribute("totalBuildingRooms", allRooms.size());
        req.setAttribute("rates", invoiceDAO.getServiceRates());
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
            int apptId = roomDAO.insertAppointment(roomId, guestName.trim(), guestPhone.trim(), visitDate);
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
