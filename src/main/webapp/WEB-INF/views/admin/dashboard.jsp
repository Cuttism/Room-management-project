<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/WEB-INF/views/shared/header.jsp">
    <jsp:param name="pageTitle" value="Tổng Quan Hệ Thống & Lịch Sử Hẹn Xem Phòng" />
</jsp:include>
<jsp:include page="/WEB-INF/views/shared/sidebar.jsp">
    <jsp:param name="activeMenu" value="dashboard" />
    <jsp:param name="pageTitle" value="Bảng Điều Khiển Quản Lý" />
</jsp:include>

<style>
    .dash-nav-tabs .nav-link {
        color: #475569;
        font-weight: 600;
        border: 1px solid transparent;
        border-radius: 0;
        padding: 0.6rem 1.2rem;
    }
    .dash-nav-tabs .nav-link.active {
        background-color: #0f172a;
        color: #ffffff;
    }
    .appt-filter-btn.active {
        background-color: #0f172a;
        color: #ffffff;
        border-color: #0f172a;
    }
</style>

<!-- Dashboard Top Tabs Switcher: Overview vs Room Viewing Appointments History -->
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <ul class="nav dash-nav-tabs bg-white p-1 border gap-1" id="dashboardTabNav" role="tablist">
        <li class="nav-item" role="presentation">
            <button class="nav-link ${param.tab != 'appointments' ? 'active' : ''}"
                    id="overview-tab-btn"
                    data-bs-toggle="tab"
                    data-bs-target="#tabOverviewPane"
                    type="button"
                    role="tab">
                <i class="bi bi-grid-1x2-fill me-2"></i>Tổng quan & Doanh thu
            </button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link ${param.tab == 'appointments' ? 'active' : ''} d-flex align-items-center gap-2"
                    id="appointments-tab-btn"
                    data-bs-toggle="tab"
                    data-bs-target="#tabAppointmentsPane"
                    type="button"
                    role="tab">
                <i class="bi bi-calendar2-week-fill"></i>
                <span>Lịch sử hẹn xem phòng</span>
                <span class="badge bg-secondary-subtle text-dark">${allAppointments != null ? allAppointments.size() : 0}</span>
                <c:if test="${not empty appointments}">
                    <span class="badge bg-danger" title="Số khách đang chờ gặp">${appointments.size()} chờ gặp</span>
                </c:if>
            </button>
        </li>
    </ul>

    <div class="small text-muted">
        <i class="bi bi-calendar3 me-1"></i>Kỳ thống kê: <strong>Tháng ${currentMonth}/${currentYear}</strong>
    </div>
</div>

<!-- Notification Alert -->
<c:if test="${not empty param.msg}">
    <div class="alert alert-success alert-dismissible fade show card-custom border-0 border-start border-success border-4 mb-4" role="alert">
        <i class="bi bi-check-circle-fill me-2 text-success"></i>
        <strong>Thành công:</strong>
        <c:choose>
            <c:when test="${param.msg == 'AppointmentUpdated'}">Đã cập nhật trạng thái lịch hẹn xem phòng trong cơ sở dữ liệu!</c:when>
            <c:otherwise>Thao tác đã được ghi nhận trên hệ thống!</c:otherwise>
        </c:choose>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<div class="tab-content" id="dashboardTabContent">

    <!-- ===================================================================== -->
    <!-- TAB 1: TỔNG QUAN & DOANH THU (OVERVIEW)                               -->
    <!-- ===================================================================== -->
    <div class="tab-pane fade ${param.tab != 'appointments' ? 'show active' : ''}" id="tabOverviewPane" role="tabpanel">

        <!-- Quick Notification Banner when there are guests waiting to visit -->
        <c:if test="${not empty appointments}">
            <div class="card-custom p-3 mb-4 border-start border-primary border-4 bg-primary bg-opacity-10">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-2 mb-2">
                    <div>
                        <h6 class="fw-bold text-slate-800 mb-0">
                            <i class="bi bi-calendar-check-fill text-primary me-2"></i>
                            Thông báo đặt lịch hẹn: Hiện có ${appointments.size()} khách đang chờ gặp xem phòng
                        </h6>
                        <small class="text-muted">Bấm vào tab "Lịch sử hẹn xem phòng" để quản lý toàn bộ lịch sử và chuyển trạng thái ký hợp đồng</small>
                    </div>
                    <button type="button" class="btn btn-sm btn-primary fw-semibold" onclick="document.getElementById('appointments-tab-btn').click()">
                        <i class="bi bi-list-check me-1"></i>Mở tab Lịch sử hẹn (${allAppointments.size()})
                    </button>
                </div>
                <div class="d-flex flex-wrap gap-2 mt-2">
                    <c:forEach items="${appointments}" var="appt">
                        <div class="bg-white p-2 px-3 border d-inline-flex flex-wrap align-items-center gap-3 shadow-sm">
                            <div>
                                <span class="badge bg-dark me-1">P.${appt.room.roomNumber}</span>
                                <strong class="small text-slate-800"><c:out value="${appt.guestName}" /></strong>
                                <span class="small text-primary fw-semibold ms-1"><i class="bi bi-telephone-fill me-1"></i><c:out value="${appt.guestPhone}" /></span>
                                <span class="small text-muted ms-2">Hẹn ngày: <strong>${appt.visitDate}</strong></span>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </c:if>

        <!-- Pending VietQR Verification Banner -->
        <c:if test="${not empty pendingInvoices}">
            <div class="card-custom p-3 mb-4 border-start border-warning border-4 bg-warning bg-opacity-10">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-2 mb-2">
                    <div>
                        <h6 class="fw-bold text-slate-800 mb-0">
                            <i class="bi bi-hourglass-split text-warning me-2"></i>
                            Có ${pendingInvoices.size()} hóa đơn khách vừa chuyển khoản VietQR đang chờ xác nhận
                        </h6>
                        <small class="text-muted">Vui lòng kiểm tra biến động số dư ngân hàng và bấm Duyệt ngay bên dưới</small>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/invoices" class="btn btn-sm btn-outline-dark">
                        Xem tất cả hóa đơn
                    </a>
                </div>
                <div class="d-flex flex-wrap gap-2 mt-2">
                    <c:forEach items="${pendingInvoices}" var="pInv">
                        <div class="bg-white p-2 border d-inline-flex align-items-center gap-3 shadow-sm">
                            <div>
                                <span class="badge bg-primary-subtle text-primary me-1">P.${pInv.contract.room.roomNumber}</span>
                                <strong class="small text-slate-800"><c:out value="${pInv.contract.user.fullName}" /></strong>
                                <span class="small text-muted ms-1">(T${pInv.billingMonth}/${pInv.billingYear}: <strong><fmt:formatNumber value="${pInv.totalAmount}" pattern="#,###" /> đ</strong>)</span>
                            </div>
                            <form action="${pageContext.request.contextPath}/admin/invoices/status" method="post" class="m-0">
                                <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}" />
                                <input type="hidden" name="invoiceId" value="${pInv.invoiceId}" />
                                <input type="hidden" name="status" value="PAID" />
                                <button type="submit" class="btn btn-sm btn-warning fw-bold py-0 px-2">
                                    <i class="bi bi-check2-circle me-1"></i>Duyệt ngay
                                </button>
                            </form>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </c:if>

        <!-- TẦNG 1: 4 THẺ KPI TỔNG QUAN -->
        <div class="row g-4 mb-4">
            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card-custom p-4 border-start border-primary border-4">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <span class="text-muted small fw-medium text-uppercase">Doanh Thu T${currentMonth}/${currentYear}</span>
                            <h3 class="fw-bold text-slate-800 mb-0 mt-1">
                                <fmt:formatNumber value="${kpis.currentMonthRevenue}" pattern="#,###" /> <small class="fs-6 text-muted">đ</small>
                            </h3>
                        </div>
                        <div class="bg-primary bg-opacity-10 text-primary p-3">
                            <i class="bi bi-cash-stack fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card-custom p-4 border-start border-success border-4">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <span class="text-muted small fw-medium text-uppercase">Phòng Trống / Đang Ở</span>
                            <h3 class="fw-bold text-success mb-0 mt-1">
                                ${kpis.availableRoomsCount} <small class="fs-6 text-muted fw-normal">trống / ${kpis.occupiedRoomsCount} đang ở</small>
                            </h3>
                        </div>
                        <div class="bg-success bg-opacity-10 text-success p-3">
                            <i class="bi bi-door-open fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card-custom p-4 border-start border-danger border-4">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <span class="text-muted small fw-medium text-uppercase">Công Nợ & Chờ Duyệt</span>
                            <h3 class="fw-bold text-danger mb-0 mt-1">
                                <fmt:formatNumber value="${kpis.totalUnpaidAmount}" pattern="#,###" /> <small class="fs-6 text-muted">đ</small>
                            </h3>
                        </div>
                        <div class="bg-danger bg-opacity-10 text-danger p-3">
                            <i class="bi bi-exclamation-triangle fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card-custom p-4 border-start border-warning border-4">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <span class="text-muted small fw-medium text-uppercase">Báo Hỏng Cần Sửa</span>
                            <h3 class="fw-bold text-warning mb-0 mt-1">
                                ${kpis.openTicketsCount} <small class="fs-6 text-muted fw-normal">phiếu</small>
                            </h3>
                        </div>
                        <div class="bg-warning bg-opacity-10 text-warning p-3">
                            <i class="bi bi-tools fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- TẦNG 2: BIỂU ĐỒ DOANH THU TỪ DATABASE & TÁC VỤ NHANH (2:1) -->
        <div class="row g-4 mb-4">
            <div class="col-12 col-lg-8">
                <div class="card-custom p-4 h-100">
                    <div class="d-flex align-items-center justify-content-between mb-4">
                        <div>
                            <h6 class="fw-bold mb-1 text-slate-800">Biểu Đồ Doanh Thu Thực Thu Theo Tháng (Dữ Liệu Database)</h6>
                            <small class="text-muted">Tổng hợp trực tiếp từ các hóa đơn đã thanh toán (PAID) trong SQL Server</small>
                        </div>
                        <span class="badge bg-primary-subtle text-primary border border-primary-subtle px-3 py-2">Dữ liệu thực tế</span>
                    </div>
                    <div style="height: 280px; position: relative;">
                        <canvas id="revenueChart"></canvas>
                    </div>
                </div>
            </div>

            <div class="col-12 col-lg-4">
                <div class="card-custom p-4 h-100 d-flex flex-column justify-content-between">
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="fw-bold mb-0 text-slate-800">
                                <i class="bi bi-exclamation-octagon-fill text-danger me-1"></i>Cần Xử Lý Gấp
                            </h6>
                            <span class="badge bg-danger-subtle text-danger">
                                ${(unpaidInvoices != null ? unpaidInvoices.size() : 0) + (urgentTickets != null ? urgentTickets.size() : 0)} mục
                            </span>
                        </div>

                        <!-- Danh sách Hóa đơn chưa thu & Phiếu báo hỏng (Mục 9.6) -->
                        <div class="d-flex flex-column gap-2 mb-3" style="max-height: 195px; overflow-y: auto;">
                            <c:forEach items="${unpaidInvoices}" var="uInv" end="2">
                                <div class="p-2 border bg-danger bg-opacity-10 d-flex justify-content-between align-items-center">
                                    <div class="small">
                                        <span class="badge bg-danger me-1">Hóa đơn trễ</span>
                                        <strong class="text-slate-800">P.${uInv.contract.room.roomNumber}</strong>
                                        <span class="text-muted">(&#8363;<fmt:formatNumber value="${uInv.totalAmount}" pattern="#,###" />)</span>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/invoices" class="btn btn-sm btn-link text-danger p-0 fw-semibold text-decoration-none">Thu</a>
                                </div>
                            </c:forEach>

                            <c:forEach items="${urgentTickets}" var="uTick" end="2">
                                <div class="p-2 border bg-warning bg-opacity-10 d-flex justify-content-between align-items-center">
                                    <div class="small text-truncate me-2">
                                        <span class="badge bg-warning text-dark me-1">Báo hỏng</span>
                                        <strong class="text-slate-800">P.${uTick.room.roomNumber}:</strong>
                                        <span class="text-slate-700"><c:out value="${uTick.title}" /></span>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/tickets" class="btn btn-sm btn-link text-warning-emphasis p-0 fw-semibold text-decoration-none">Xử lý</a>
                                </div>
                            </c:forEach>

                            <c:if test="${empty unpaidInvoices and empty urgentTickets}">
                                <div class="text-center py-3 text-muted small border bg-light">
                                    <i class="bi bi-check2-all text-success fs-5 d-block mb-1"></i>
                                    Không có hóa đơn trễ hạn hay sự cố tồn đọng!
                                </div>
                            </c:if>
                        </div>

                        <!-- Tác vụ nhanh -->
                        <div class="d-flex flex-wrap gap-1 mb-2">
                            <a href="${pageContext.request.contextPath}/admin/billing" class="btn btn-sm btn-primary flex-fill fw-medium">
                                <i class="bi bi-lightning-charge-fill me-1"></i>Chốt điện nước T${currentMonth}
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/contracts/create" class="btn btn-sm btn-outline-success flex-fill fw-medium">
                                <i class="bi bi-file-earmark-plus me-1"></i>Ký HĐ mới
                            </a>
                        </div>
                    </div>

                    <div class="border-top pt-3 mt-2">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="small text-muted">Tỉ lệ lấp đầy phòng:</span>
                            <span class="small fw-bold">${kpis.occupiedRoomsCount} / ${(kpis.occupiedRoomsCount + kpis.availableRoomsCount)} phòng</span>
                        </div>
                        <div class="progress" style="height: 8px;">
                            <c:set var="totalRooms" value="${kpis.occupiedRoomsCount + kpis.availableRoomsCount}" />
                            <c:set var="occupancyRate" value="${totalRooms > 0 ? (kpis.occupiedRoomsCount * 100 / totalRooms) : 0}" />
                            <div class="progress-bar bg-success" role="progressbar" style="width: ${occupancyRate}%"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- TẦNG 3: BẢNG HÓA ĐƠN GẦN ĐÂY -->
        <div class="card-custom mb-4">
            <div class="card-header bg-white py-3 px-4 border-bottom d-flex align-items-center justify-content-between">
                <h6 class="fw-bold mb-0 text-slate-800">Hóa Đơn Thu Phí Gần Nhất</h6>
                <a href="${pageContext.request.contextPath}/admin/invoices" class="btn btn-sm btn-link text-decoration-none">Xem toàn bộ <i class="bi bi-arrow-right"></i></a>
            </div>
            <div class="table-responsive">
                <table class="table table-custom table-hover align-middle mb-0">
                    <thead>
                        <tr>
                            <th>Mã HĐ</th>
                            <th>Phòng</th>
                            <th>Khách thuê</th>
                            <th>Kỳ thu</th>
                            <th>Điện (Số)</th>
                            <th>Nước (Số)</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${recentInvoices}" var="inv">
                            <tr>
                                <td class="fw-medium text-primary">#INV-${inv.invoiceId}</td>
                                <td><span class="badge bg-light text-dark border px-2 py-1">P.${inv.contract.room.roomNumber}</span></td>
                                <td><c:out value="${inv.contract.user.fullName}" /></td>
                                <td>T${inv.billingMonth}/${inv.billingYear}</td>
                                <td>${inv.elecUsage} kWh</td>
                                <td>${inv.waterUsage} m³</td>
                                <td class="fw-bold text-slate-800"><fmt:formatNumber value="${inv.totalAmount}" pattern="#,###" /> đ</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${inv.paymentStatus == 'PAID'}">
                                            <span class="badge bg-success bg-opacity-10 text-success badge-status"><i class="bi bi-check2 me-1"></i>Đã thanh toán</span>
                                        </c:when>
                                        <c:when test="${inv.paymentStatus == 'PENDING'}">
                                            <span class="badge bg-warning bg-opacity-10 text-warning badge-status"><i class="bi bi-hourglass-split me-1"></i>Chờ xác nhận</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger bg-opacity-10 text-danger badge-status"><i class="bi bi-clock-history me-1"></i>Chưa thanh toán</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty recentInvoices}">
                            <tr>
                                <td colspan="8" class="text-center py-4 text-muted">Chưa có hóa đơn nào được tạo gần đây.</td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- ===================================================================== -->
    <!-- TAB 2: LỊCH SỬ HẸN XEM PHÒNG CỦA TẤT CẢ KHÁCH (APPOINTMENT HISTORY)   -->
    <!-- ===================================================================== -->
    <div class="tab-pane fade ${param.tab == 'appointments' ? 'show active' : ''}" id="tabAppointmentsPane" role="tabpanel">

        <!-- Header & Filter Pills for Appointment History -->
        <div class="card-custom p-3 mb-4 d-flex flex-column flex-lg-row justify-content-between align-items-start align-items-lg-center gap-3">
            <div>
                <h5 class="fw-bold mb-1 text-slate-800">
                    <i class="bi bi-journal-check text-primary me-2"></i>Sổ Theo Dõi Lịch Sử Khách Hẹn Xem Phòng
                </h5>
                <span class="small text-muted">
                    Ghi nhận toàn bộ khách từng đặt lịch đến xem phòng, cập nhật kết quả thương lượng và tra cứu trực tiếp hợp đồng đã ký
                </span>
            </div>
            <div class="d-flex flex-wrap gap-2" id="apptFilterGroup">
                <button type="button" class="btn btn-sm btn-outline-secondary appt-filter-btn active" onclick="filterAppointments('ALL', this)">
                    Tất cả (${allAppointments != null ? allAppointments.size() : 0})
                </button>
                <button type="button" class="btn btn-sm btn-outline-warning appt-filter-btn" onclick="filterAppointments('WAITING', this)">
                    <i class="bi bi-clock-history me-1"></i>Đang chờ gặp
                </button>
                <button type="button" class="btn btn-sm btn-outline-success appt-filter-btn" onclick="filterAppointments('SIGNED', this)">
                    <i class="bi bi-file-earmark-check me-1"></i>Đã ký hợp đồng
                </button>
                <button type="button" class="btn btn-sm btn-outline-danger appt-filter-btn" onclick="filterAppointments('UNSUCCESSFUL', this)">
                    <i class="bi bi-x-circle me-1"></i>Không chốt hợp đồng
                </button>
            </div>
        </div>

        <!-- Appointment History Table -->
        <div class="card-custom">
            <div class="table-responsive">
                <table class="table table-custom table-hover align-middle mb-0">
                    <thead>
                        <tr>
                            <th>Mã hẹn</th>
                            <th>Phòng xem</th>
                            <th>Họ tên khách hẹn</th>
                            <th>Số điện thoại</th>
                            <th>Ngày hẹn đến</th>
                            <th>Thời điểm đăng ký</th>
                            <th>Trạng thái lịch hẹn</th>
                            <th style="width: 240px;">Chuyển trạng thái</th>
                            <th class="text-end" style="width: 190px;">Hợp đồng liên kết</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${allAppointments}" var="appt">
                            <c:set var="normStatus"
                                   value="${(appt.status == 'SIGNED' || appt.status == 'COMPLETED') ? 'SIGNED' : ((appt.status == 'UNSUCCESSFUL' || appt.status == 'CANCELLED') ? 'UNSUCCESSFUL' : 'WAITING')}" />
                            <tr class="appt-history-row" data-appt-group="${normStatus}">
                                <td class="fw-semibold text-primary">#AP-${appt.appointmentId}</td>
                                <td>
                                    <span class="badge bg-light text-dark border px-2 py-1 fs-6">P.${appt.room.roomNumber}</span>
                                    <div class="small text-muted mt-1">
                                        <fmt:formatNumber value="${appt.room.basePrice}" pattern="#,###" /> đ/th
                                    </div>
                                </td>
                                <td class="fw-bold text-slate-800"><c:out value="${appt.guestName}" /></td>
                                <td>
                                    <a href="tel:${appt.guestPhone}" class="text-decoration-none fw-medium">
                                        <i class="bi bi-telephone-fill text-primary me-1"></i><c:out value="${appt.guestPhone}" />
                                    </a>
                                </td>
                                <td>
                                    <strong class="text-slate-800">${appt.visitDate}</strong>
                                </td>
                                <td class="small text-muted">
                                    <fmt:formatDate value="${appt.createdDate}" pattern="dd/MM/yyyy HH:mm" />
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${normStatus == 'SIGNED'}">
                                            <span class="badge bg-success bg-opacity-10 text-success badge-status border border-success-subtle">
                                                <i class="bi bi-check-circle-fill me-1"></i>Đã ký hợp đồng
                                            </span>
                                        </c:when>
                                        <c:when test="${normStatus == 'UNSUCCESSFUL'}">
                                            <span class="badge bg-danger bg-opacity-10 text-danger badge-status border border-danger-subtle">
                                                <i class="bi bi-x-circle-fill me-1"></i>Không chốt hợp đồng
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-warning bg-opacity-10 text-warning-emphasis badge-status border border-warning-subtle">
                                                <i class="bi bi-hourglass-split me-1"></i>Đang chờ gặp
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/admin/appointments/status" method="post" class="m-0">
                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}" />
                                        <input type="hidden" name="appointmentId" value="${appt.appointmentId}" />
                                        <input type="hidden" name="fromTab" value="appointments" />
                                        <select name="status" class="form-select form-select-sm fw-medium" onchange="this.form.submit()">
                                            <option value="PENDING" ${normStatus == 'WAITING' ? 'selected' : ''}>
                                                Đang chờ gặp
                                            </option>
                                            <option value="SIGNED" ${normStatus == 'SIGNED' ? 'selected' : ''}>
                                                Đã ký hợp đồng
                                            </option>
                                            <option value="UNSUCCESSFUL" ${normStatus == 'UNSUCCESSFUL' ? 'selected' : ''}>
                                                Không chốt hợp đồng thành công
                                            </option>
                                        </select>
                                    </form>
                                </td>
                                <td class="text-end">
                                    <c:choose>
                                        <c:when test="${normStatus == 'SIGNED' and appt.contract != null}">
                                            <button type="button"
                                                    class="btn btn-sm btn-primary fw-medium"
                                                    data-bs-toggle="modal"
                                                    data-bs-target="#viewContractModal_${appt.appointmentId}">
                                                <i class="bi bi-file-earmark-text me-1"></i>Xem HĐ #HD-${appt.contract.contractId}
                                            </button>

                                            <!-- Modal Xem Chi Tiết Hợp Đồng Đã Ký -->
                                            <div class="modal fade text-start" id="viewContractModal_${appt.appointmentId}" tabindex="-1" aria-hidden="true">
                                                <div class="modal-dialog modal-dialog-centered">
                                                    <div class="modal-content border-0 shadow">
                                                        <div class="modal-header border-bottom">
                                                            <div>
                                                                <h5 class="modal-title fw-bold text-slate-800">
                                                                    <i class="bi bi-file-earmark-check text-success me-2"></i>
                                                                    Chi Tiết Hợp Đồng #HD-${appt.contract.contractId}
                                                                </h5>
                                                                <small class="text-muted">Được chốt từ lịch hẹn xem phòng #AP-${appt.appointmentId}</small>
                                                            </div>
                                                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                        </div>
                                                        <div class="modal-body p-4">
                                                            <div class="d-flex justify-content-between align-items-center bg-light p-3 border mb-3">
                                                                <div>
                                                                    <span class="small text-muted d-block">Phòng cho thuê:</span>
                                                                    <strong class="fs-5 text-primary">Phòng P.${appt.room.roomNumber}</strong>
                                                                </div>
                                                                <div class="text-end">
                                                                    <span class="small text-muted d-block">Trạng thái hợp đồng:</span>
                                                                    <c:choose>
                                                                        <c:when test="${appt.contract.status == 'ACTIVE'}">
                                                                            <span class="badge bg-success">Đang hiệu lực (ACTIVE)</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge bg-secondary">Đã thanh lý (${appt.contract.status})</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </div>
                                                            </div>

                                                            <div class="row g-3 mb-3">
                                                                <div class="col-6">
                                                                    <span class="small text-muted d-block">Khách đứng tên hợp đồng:</span>
                                                                    <strong class="text-slate-800"><c:out value="${appt.contract.user.fullName}" /></strong>
                                                                </div>
                                                                <div class="col-6">
                                                                    <span class="small text-muted d-block">Số điện thoại / Email:</span>
                                                                    <div class="fw-medium"><c:out value="${appt.contract.user.phone}" /></div>
                                                                    <small class="text-muted"><c:out value="${appt.contract.user.email}" /></small>
                                                                </div>
                                                                <div class="col-6">
                                                                    <span class="small text-muted d-block">Ngày bắt đầu thuê:</span>
                                                                    <strong class="text-slate-800">${appt.contract.startDate}</strong>
                                                                </div>
                                                                <div class="col-6">
                                                                    <span class="small text-muted d-block">Ngày kết thúc hợp đồng:</span>
                                                                    <strong class="text-danger">${appt.contract.endDate}</strong>
                                                                </div>
                                                                <div class="col-6">
                                                                    <span class="small text-muted d-block">Giá thuê hàng tháng:</span>
                                                                    <strong class="text-primary">
                                                                        <fmt:formatNumber value="${appt.room.basePrice}" pattern="#,###" /> đ
                                                                    </strong>
                                                                </div>
                                                                <div class="col-6">
                                                                    <span class="small text-muted d-block">Số tiền đặt cọc:</span>
                                                                    <strong class="text-success">
                                                                        <fmt:formatNumber value="${appt.contract.depositAmount}" pattern="#,###" /> đ
                                                                    </strong>
                                                                </div>
                                                            </div>
                                                        </div>
                                                        <div class="modal-footer border-top d-flex justify-content-between">
                                                            <a href="${pageContext.request.contextPath}/admin/contracts" class="btn btn-outline-primary btn-sm">
                                                                <i class="bi bi-box-arrow-up-right me-1"></i>Đi tới Quản lý Hợp đồng
                                                            </a>
                                                            <button type="button" class="btn btn-light btn-sm" data-bs-dismiss="modal">Đóng</button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:when>
                                        <c:when test="${normStatus == 'SIGNED' and appt.contract == null}">
                                            <a href="${pageContext.request.contextPath}/admin/contracts/create?roomId=${appt.roomId}"
                                               class="btn btn-sm btn-outline-success fw-medium">
                                                <i class="bi bi-file-earmark-plus me-1"></i>Lập hợp đồng
                                            </a>
                                        </c:when>
                                        <c:when test="${normStatus == 'WAITING'}">
                                            <a href="${pageContext.request.contextPath}/admin/contracts/create?roomId=${appt.roomId}"
                                               class="btn btn-sm btn-outline-primary">
                                                <i class="bi bi-pen me-1"></i>Ký HĐ mới
                                            </a>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small">&mdash; Không ký HĐ &mdash;</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>

                        <c:if test="${empty allAppointments}">
                            <tr>
                                <td colspan="9" class="text-center py-5 text-muted">
                                    <i class="bi bi-calendar-x fs-1 d-block mb-2 text-secondary"></i>
                                    Chưa có lịch sử khách hẹn xem phòng nào trong hệ thống.
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Script vẽ biểu đồ Revenue Chart.js & Bộ lọc Lịch sử hẹn -->
<script>
    function filterAppointments(group, btnEl) {
        document.querySelectorAll('#apptFilterGroup .appt-filter-btn').forEach(b => b.classList.remove('active'));
        if (btnEl) btnEl.classList.add('active');

        document.querySelectorAll('.appt-history-row').forEach(row => {
            const rowGroup = row.getAttribute('data-appt-group');
            row.classList.toggle('d-none', !(group === 'ALL' || rowGroup === group));
        });
    }

    document.addEventListener("DOMContentLoaded", function () {
        const canvasEl = document.getElementById('revenueChart');
        if (!canvasEl) return;
        const ctx = canvasEl.getContext('2d');

        const labels = [
            <c:forEach items="${revenueStats}" var="entry" varStatus="st">
                '${entry.key}'${!st.last ? ',' : ''}
            </c:forEach>
        ];
        const dataValues = [
            <c:forEach items="${revenueStats}" var="entry" varStatus="st">
                ${entry.value != null ? entry.value : 0}${!st.last ? ',' : ''}
            </c:forEach>
        ];

        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Doanh thu thực thu (VNĐ)',
                    data: dataValues,
                    backgroundColor: '#2563eb',
                    borderRadius: 0,
                    maxBarThickness: 48
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(context.raw);
                            }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(value) {
                                return (value / 1000000).toFixed(1) + ' Tr';
                            }
                        },
                        grid: { borderDash: [4, 4], color: '#f1f5f9' }
                    },
                    x: {
                        grid: { display: false }
                    }
                }
            }
        });
    });
</script>

<jsp:include page="/WEB-INF/views/shared/footer.jsp" />
