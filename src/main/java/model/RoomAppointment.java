package model;

import java.io.Serializable;
import java.sql.Date;
import java.sql.Timestamp;

/**
 * Entity representing a guest's room viewing / reservation appointment (RoomAppointments table).
 */
public class RoomAppointment implements Serializable {
    private static final long serialVersionUID = 1L;

    private int appointmentId;
    private int roomId;
    private String guestName;
    private String guestPhone;
    private Date visitDate;
    private String status; // "PENDING" (Đang chờ gặp), "SIGNED" (Đã ký hợp đồng), "UNSUCCESSFUL" (Không chốt hợp đồng thành công)
    private Timestamp createdDate;
    private Integer contractId;
    private Room room;
    private Contract contract;

    public RoomAppointment() {
    }

    public RoomAppointment(int appointmentId, int roomId, String guestName, String guestPhone,
                           Date visitDate, String status, Timestamp createdDate) {
        this.appointmentId = appointmentId;
        this.roomId = roomId;
        this.guestName = guestName;
        this.guestPhone = guestPhone;
        this.visitDate = visitDate;
        this.status = status;
        this.createdDate = createdDate;
    }

    public int getAppointmentId() {
        return appointmentId;
    }

    public void setAppointmentId(int appointmentId) {
        this.appointmentId = appointmentId;
    }

    public int getRoomId() {
        return roomId;
    }

    public void setRoomId(int roomId) {
        this.roomId = roomId;
    }

    public String getGuestName() {
        return guestName;
    }

    public void setGuestName(String guestName) {
        this.guestName = guestName;
    }

    public String getGuestPhone() {
        return guestPhone;
    }

    public void setGuestPhone(String guestPhone) {
        this.guestPhone = guestPhone;
    }

    public Date getVisitDate() {
        return visitDate;
    }

    public void setVisitDate(Date visitDate) {
        this.visitDate = visitDate;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreatedDate() {
        return createdDate;
    }

    public void setCreatedDate(Timestamp createdDate) {
        this.createdDate = createdDate;
    }

    public Room getRoom() {
        return room;
    }

    public void setRoom(Room room) {
        this.room = room;
    }

    public Integer getContractId() {
        return contractId;
    }

    public void setContractId(Integer contractId) {
        this.contractId = contractId;
    }

    public Contract getContract() {
        return contract;
    }

    public void setContract(Contract contract) {
        this.contract = contract;
    }
}
