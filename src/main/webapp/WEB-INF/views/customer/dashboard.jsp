<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/WEB-INF/views/shared/client-header.jsp">
    <jsp:param name="pageTitle" value="Tổng Quan Phòng & Hợp Đồng Của Tôi" />
    <jsp:param name="activeNav" value="contract" />
</jsp:include>

<div class="container py-5">
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
        <div>
            <h4 class="fw-bold text-slate-800 mb-1">Không Gian Thuê Của Tôi</h4>
            <span class="text-muted small">Theo dõi hợp đồng, tiện ích phòng đang ở, tiến độ thời hạn thuê và thông báo hóa đơn</span>
        </div>
        <c:if test="${contract != null}">
            <span class="badge bg-success px-3 py-2 fs-6"><i class="bi bi-shield-check me-1"></i>Hợp đồng #HD-${contract.contractId} đang hiệu lực</span>
        </c:if>
    </div>

    <!-- Unpaid / Pending Invoice Live Alert Banner -->
    <c:if test="${currentUnpaidInvoice != null}">
        <div class="card border-0 shadow-sm rounded-4 p-3 mb-4 ${currentUnpaidInvoice.paymentStatus == 'PENDING' ? 'bg-warning bg-opacity-10 border-start border-warning border-4' : 'bg-danger bg-opacity-10 border-start border-danger border-4'}">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3">
                <div>
                    <c:choose>
                        <c:when test="${currentUnpaidInvoice.paymentStatus == 'PENDING'}">
                            <h6 class="fw-bold text-slate-800 mb-1">
                                <i class="bi bi-hourglass-split text-warning me-2"></i>
                                Hóa đơn Tháng ${currentUnpaidInvoice.billingMonth}/${currentUnpaidInvoice.billingYear} đang chờ chủ trọ xác nhận
                            </h6>
                            <span class="small text-muted">Số tiền chuyển khoản: <strong><fmt:formatNumber value="${currentUnpaidInvoice.totalAmount}" pattern="#,###" /> đ</strong> (#INV-${currentUnpaidInvoice.invoiceId})</span>
                        </c:when>
                        <c:otherwise>
                            <h6 class="fw-bold text-danger mb-1">
                                <i class="bi bi-bell-fill me-2"></i>
                                Bạn có hóa đơn Tháng ${currentUnpaidInvoice.billingMonth}/${currentUnpaidInvoice.billingYear} cần thanh toán
                            </h6>
                            <span class="small text-slate-700">Tổng số tiền: <strong><fmt:formatNumber value="${currentUnpaidInvoice.totalAmount}" pattern="#,###" /> đ</strong> (Điện: ${currentUnpaidInvoice.newElec - currentUnpaidInvoice.oldElec} kWh, Nước: ${currentUnpaidInvoice.newWater - currentUnpaidInvoice.oldWater} m³)</span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <a href="${pageContext.request.contextPath}/customer/invoices" class="btn btn-sm ${currentUnpaidInvoice.paymentStatus == 'PENDING' ? 'btn-outline-dark' : 'btn-danger'} fw-semibold px-3">
                    <i class="bi bi-qr-code me-1"></i>Xem & Thanh toán ngay
                </a>
            </div>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${contract != null}">
            <!-- Top 3 Summary KPI Cards for Tenant -->
            <div class="row g-3 mb-4">
                <div class="col-12 col-md-4">
                    <div class="card border-0 shadow-sm rounded-4 p-3 h-100">
                        <div class="d-flex align-items-center justify-content-between">
                            <div>
                                <span class="small text-muted">Phòng đang ở</span>
                                <h4 class="fw-bold text-primary mb-0 mt-1">Phòng ${contract.room.roomNumber}</h4>
                                <small class="text-muted">Tối đa ${contract.room.maxOccupants} người ở</small>
                            </div>
                            <div class="rounded-3 bg-primary bg-opacity-10 text-primary p-3">
                                <i class="bi bi-house-heart fs-3"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-md-4">
                    <div class="card border-0 shadow-sm rounded-4 p-3 h-100">
                        <div class="d-flex align-items-center justify-content-between">
                            <div>
                                <span class="small text-muted">Kỳ hóa đơn gần nhất</span>
                                <h4 class="fw-bold text-slate-800 mb-0 mt-1">
                                    <c:choose>
                                        <c:when test="${latestInvoice != null}">
                                            <fmt:formatNumber value="${latestInvoice.totalAmount}" pattern="#,###" /> đ
                                        </c:when>
                                        <c:otherwise>Chưa phát sinh</c:otherwise>
                                    </c:choose>
                                </h4>
                                <small class="text-muted">
                                    ${latestInvoice != null ? 'Kỳ T'.concat(latestInvoice.billingMonth).concat('/').concat(latestInvoice.billingYear) : 'Chờ kỳ chốt cuối tháng'}
                                </small>
                            </div>
                            <div class="rounded-3 bg-success bg-opacity-10 text-success p-3">
                                <i class="bi bi-receipt-cutoff fs-3"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-md-4">
                    <div class="card border-0 shadow-sm rounded-4 p-3 h-100">
                        <div class="d-flex align-items-center justify-content-between">
                            <div>
                                <span class="small text-muted">Yêu cầu bảo trì đang mở</span>
                                <h4 class="fw-bold text-warning mb-0 mt-1">${openTicketCount} phiếu</h4>
                                <small class="text-muted"><a href="${pageContext.request.contextPath}/customer/tickets" class="text-decoration-none">Gửi hoặc theo dõi sửa chữa</a></small>
                            </div>
                            <div class="rounded-3 bg-warning bg-opacity-10 text-warning p-3">
                                <i class="bi bi-tools fs-3"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row g-4">
                <!-- Left Column: Contract Details + Timeline + Room Amenities -->
                <div class="col-12 col-lg-8">
                    <div class="card border-0 shadow-sm rounded-4 p-4 mb-4">
                        <div class="d-flex justify-content-between align-items-center pb-3 mb-4 border-bottom">
                            <div>
                                <span class="text-muted small">Hợp đồng thuê nhà chính thức:</span>
                                <h5 class="fw-bold text-slate-800 mb-0">Mã hợp đồng #HD-${contract.contractId} &mdash; Phòng ${contract.room.roomNumber}</h5>
                            </div>
                            <a href="${pageContext.request.contextPath}/customer/profile" class="btn btn-sm btn-outline-secondary">
                                <i class="bi bi-person-gear me-1"></i>Hồ sơ của tôi
                            </a>
                        </div>

                        <div class="row g-3 mb-4">
                            <div class="col-sm-6">
                                <span class="text-muted small d-block">Ngày bắt đầu thuê:</span>
                                <strong class="fs-6 text-slate-800">${contract.startDate}</strong>
                            </div>
                            <div class="col-sm-6">
                                <span class="text-muted small d-block">Ngày hết hạn hợp đồng:</span>
                                <strong class="fs-6 text-danger">${contract.endDate}</strong>
                            </div>
                            <div class="col-sm-6">
                                <span class="text-muted small d-block">Giá thuê cố định hàng tháng:</span>
                                <strong class="fs-6 text-primary"><fmt:formatNumber value="${contract.room.basePrice}" pattern="#,###" /> đ</strong>
                            </div>
                            <div class="col-sm-6">
                                <span class="text-muted small d-block">Số tiền đặt cọc đang giữ:</span>
                                <strong class="fs-6 text-success"><fmt:formatNumber value="${contract.depositAmount}" pattern="#,###" /> đ</strong>
                            </div>
                        </div>

                        <!-- Contract Progress Timeline Bar -->
                        <c:if test="${remainingDays != null}">
                            <div class="bg-light p-3 rounded-3 border mb-4">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="small fw-semibold text-slate-700">
                                        <i class="bi bi-calendar-range me-1 text-primary"></i>Tiến độ thời hạn hợp đồng
                                    </span>
                                    <span class="badge bg-primary-subtle text-primary border border-primary-subtle">
                                        Còn ${remainingDays} ngày hiệu lực (${progressPct}%)
                                    </span>
                                </div>
                                <div class="progress" style="height: 8px;">
                                    <div class="progress-bar bg-primary" role="progressbar" style="width: ${progressPct}%"></div>
                                </div>
                            </div>
                        </c:if>

                        <!-- Room Amenities & Description -->
                        <h6 class="fw-bold text-slate-800 mb-2">Tiện ích & Trang thiết bị bàn giao trong phòng:</h6>
                        <div class="d-flex flex-wrap gap-2 mb-3">
                            <c:forEach items="${contract.room.amenities.split(',')}" var="am">
                                <span class="badge bg-light text-dark border px-3 py-2">
                                    <i class="bi bi-check2-circle text-success me-1"></i>${am.trim()}
                                </span>
                            </c:forEach>
                        </div>
                        <p class="small text-muted mb-0">
                            ${not empty contract.room.description ? contract.room.description : 'Phòng được trang bị đầy đủ tiện nghi tiêu chuẩn, an ninh vân tay 24/7.'}
                        </p>
                    </div>
                </div>

                <!-- Right Column: Room Photo, Fixed Rates & Quick Support -->
                <div class="col-12 col-lg-4">
                    <div class="card border-0 shadow-sm rounded-4 overflow-hidden mb-4">
                        <c:if test="${not empty contract.room.images}">
                            <img src="${pageContext.request.contextPath}/${contract.room.images[0].imageUrl}"
                                 class="w-100 object-fit-cover" style="height: 190px;" alt="Phòng ${contract.room.roomNumber}">
                        </c:if>
                        <div class="p-4">
                            <h6 class="fw-bold text-slate-800 mb-3">Biểu Phí Dịch Vụ Áp Dụng</h6>
                            <ul class="list-unstyled small mb-0">
                                <li class="d-flex justify-content-between py-2 border-bottom">
                                    <span class="text-muted">Điện sinh hoạt:</span>
                                    <strong><fmt:formatNumber value="${rates.electricityPerKwh}" pattern="#,###" /> đ/kWh</strong>
                                </li>
                                <li class="d-flex justify-content-between py-2 border-bottom">
                                    <span class="text-muted">Nước sinh hoạt:</span>
                                    <strong><fmt:formatNumber value="${rates.waterPerM3}" pattern="#,###" /> đ/m³</strong>
                                </li>
                                <li class="d-flex justify-content-between py-2 border-bottom">
                                    <span class="text-muted">Internet / Wifi:</span>
                                    <strong><fmt:formatNumber value="${rates.internetFee}" pattern="#,###" /> đ/tháng</strong>
                                </li>
                                <li class="d-flex justify-content-between py-2">
                                    <span class="text-muted">Vệ sinh & Rác:</span>
                                    <strong><fmt:formatNumber value="${rates.trashFee}" pattern="#,###" /> đ/tháng</strong>
                                </li>
                            </ul>
                        </div>
                    </div>

                    <div class="card border-0 shadow-sm rounded-4 p-4 text-center">
                        <h6 class="fw-bold text-slate-800 mb-2">Thao Tác Nhanh</h6>
                        <p class="small text-muted mb-3">Gửi yêu cầu sửa chữa kỹ thuật hoặc tra cứu phiếu thu hàng tháng</p>
                        <div class="d-grid gap-2">
                            <a href="${pageContext.request.contextPath}/customer/invoices" class="btn btn-primary fw-medium">
                                <i class="bi bi-receipt me-1"></i> Xem hóa đơn & VietQR
                            </a>
                            <a href="${pageContext.request.contextPath}/customer/tickets" class="btn btn-outline-primary fw-medium">
                                <i class="bi bi-tools me-1"></i> Gửi phiếu báo hỏng thiết bị
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card border-0 shadow-sm rounded-4 p-5 text-center">
                <i class="bi bi-file-earmark-x fs-1 text-muted mb-3 d-block"></i>
                <h5 class="fw-bold text-slate-700">Bạn hiện chưa có hợp đồng thuê phòng nào đang hoạt động.</h5>
                <p class="text-muted small mb-4">Vui lòng liên hệ với chủ trọ để kích hoạt hợp đồng thuê hoặc tìm kiếm phòng trống bên dưới.</p>
                <div>
                    <a href="${pageContext.request.contextPath}/guest/rooms" class="btn btn-primary px-4">Xem danh sách phòng trống</a>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/WEB-INF/views/shared/client-footer.jsp" />
