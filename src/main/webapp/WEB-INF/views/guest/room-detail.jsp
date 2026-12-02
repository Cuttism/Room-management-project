<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/WEB-INF/views/shared/client-header.jsp">
    <jsp:param name="pageTitle" value="Chi Tiết Phòng ${room.roomNumber} - NhaTroSmart" />
    <jsp:param name="activeNav" value="rooms" />
</jsp:include>

<style>
    .thumb-selector {
        cursor: pointer;
        border: 2px solid transparent;
        opacity: 0.7;
        transition: opacity 0.15s ease, border-color 0.15s ease;
    }
    .thumb-selector:hover, .thumb-selector.active {
        opacity: 1;
        border-color: #2563eb;
    }
</style>

<div class="container py-4">
    <!-- Breadcrumb -->
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/guest/rooms" class="text-decoration-none">Danh sách phòng trống</a></li>
            <li class="breadcrumb-item active" aria-current="page">Phòng ${room.roomNumber}</li>
        </ol>
    </nav>

    <c:if test="${param.msg == 'AppointmentBooked'}">
        <div class="alert alert-success alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i>
            <strong>Đặt lịch hẹn thành công!</strong> Yêu cầu hẹn xem & giữ <strong>Phòng ${room.roomNumber}</strong> của bạn đã được lưu vào hệ thống và gửi thông báo trực tiếp tới Bảng điều khiển của Chủ nhà trọ.
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${param.error == 'InvalidBooking' or param.error == 'BookingFailed'}">
        <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <strong>Không thể đặt lịch:</strong> Vui lòng nhập đầy đủ Họ tên, Số điện thoại hợp lệ (10 chữ số bắt đầu bằng số 0) và Ngày hẹn xem phòng!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <div class="row g-4">
        <!-- Left Column: Interactive Photo Gallery + Description + Live Monthly Budget Calculator -->
        <div class="col-12 col-lg-7">
            <div class="bg-white border overflow-hidden mb-3">
                <c:choose>
                    <c:when test="${not empty images}">
                        <div id="roomCarousel" class="carousel slide" data-bs-ride="false">
                            <div class="carousel-inner">
                                <c:forEach items="${images}" var="img" varStatus="loop">
                                    <div class="carousel-item ${loop.first ? 'active' : ''}">
                                        <img src="${pageContext.request.contextPath}/${img.imageUrl}" class="d-block w-100 object-fit-cover" style="height: 430px;" alt="Ảnh phòng ${room.roomNumber}">
                                    </div>
                                </c:forEach>
                            </div>
                            <c:if test="${images.size() > 1}">
                                <button class="carousel-control-prev" type="button" data-bs-target="#roomCarousel" data-bs-slide="prev">
                                    <span class="carousel-control-prev-icon"></span>
                                </button>
                                <button class="carousel-control-next" type="button" data-bs-target="#roomCarousel" data-bs-slide="next">
                                    <span class="carousel-control-next-icon"></span>
                                </button>
                            </c:if>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="bg-light d-flex align-items-center justify-content-center text-muted" style="height: 430px;">
                            <i class="bi bi-image fs-1 me-2"></i> Chưa có hình ảnh hiển thị
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Clickable Thumbnail Strip -->
            <c:if test="${images.size() > 1}">
                <div class="d-flex gap-2 overflow-auto pb-2 mb-3">
                    <c:forEach items="${images}" var="img" varStatus="loop">
                        <img src="${pageContext.request.contextPath}/${img.imageUrl}"
                             class="object-fit-cover thumb-selector ${loop.first ? 'active' : ''}"
                             style="width: 92px; height: 66px;"
                             onclick="goToSlide(${loop.index}, this)"
                             alt="Thumbnail ${loop.index + 1}">
                    </c:forEach>
                </div>
            </c:if>

            <!-- Detailed Description & Amenities -->
            <div class="bg-white border p-4 mb-4">
                <h5 class="fw-bold mb-3 text-slate-800">Thông Tin & Tiện Nghi Phòng ${room.roomNumber}</h5>
                <p class="text-slate-700" style="white-space: pre-line; line-height: 1.7;">
                    <c:out value="${not empty room.description ? room.description : 'Phòng trọ thiết kế hiện đại, thoáng mát và sạch sẽ. Tự do giờ giấc, khóa cổng vân tay và camera an ninh 24/7.'}" />
                </p>

                <h6 class="fw-bold mb-3 mt-4 text-slate-800">Trang thiết bị bàn giao sẵn trong phòng:</h6>
                <div class="d-flex flex-wrap gap-2">
                    <c:forEach items="${room.amenities.split(',')}" var="amenity">
                        <span class="badge bg-light text-dark border px-3 py-2 fs-6">
                            <i class="bi bi-check-lg text-success me-1"></i> ${amenity.trim()}
                        </span>
                    </c:forEach>
                </div>
            </div>

            <!-- THE LIVE THING: Interactive Monthly Rental Cost Estimator -->
            <div class="bg-white border p-4">
                <h5 class="fw-bold text-slate-800 mb-1">
                    <i class="bi bi-calculator text-primary me-2"></i>Công Cụ Ước Tính Tổng Chi Phí Hàng Tháng
                </h5>
                <p class="small text-muted mb-4">
                    Kéo thanh trượt để ước tính tổng số tiền thực tế hàng tháng dựa trên nhu cầu sử dụng điện, nước của bạn và bảng giá niêm yết của tòa nhà.
                </p>

                <div class="row g-4 mb-3">
                    <div class="col-md-6">
                        <div class="d-flex justify-content-between mb-1">
                            <label for="estElecRange" class="small fw-semibold">Dự kiến Điện dùng / tháng:</label>
                            <strong class="small text-primary" id="estElecLabel">60 kWh</strong>
                        </div>
                        <input type="range" class="form-range" id="estElecRange" min="0" max="250" step="5" value="60">
                        <div class="d-flex justify-content-between small text-muted" style="font-size: 0.75rem;">
                            <span>0 kWh</span>
                            <span>Đơn giá: <fmt:formatNumber value="${rates.electricityPerKwh}" pattern="#,###" /> đ/kWh</span>
                            <span>250 kWh</span>
                        </div>
                    </div>

                    <div class="col-md-6">
                        <div class="d-flex justify-content-between mb-1">
                            <label for="estWaterRange" class="small fw-semibold">Dự kiến Nước dùng / tháng:</label>
                            <strong class="small text-primary" id="estWaterLabel">4 m³</strong>
                        </div>
                        <input type="range" class="form-range" id="estWaterRange" min="0" max="20" step="1" value="4">
                        <div class="d-flex justify-content-between small text-muted" style="font-size: 0.75rem;">
                            <span>0 m³</span>
                            <span>Đơn giá: <fmt:formatNumber value="${rates.waterPerM3}" pattern="#,###" /> đ/m³</span>
                            <span>20 m³</span>
                        </div>
                    </div>
                </div>

                <div class="bg-light p-3 border d-flex flex-column flex-sm-row justify-content-between align-items-start align-items-sm-center gap-2">
                    <div>
                        <div class="small text-muted">Tổng chi phí ước tính trọn gói (Phòng + Điện + Nước + Wifi + Rác):</div>
                        <div class="small text-slate-700" id="estBreakdownText"></div>
                    </div>
                    <div class="fs-4 fw-bold text-primary text-nowrap" id="estGrandTotalDisplay"></div>
                </div>
            </div>
        </div>

        <!-- Right Column: Transparent Pricing Card & Booking Modal Trigger -->
        <div class="col-12 col-lg-5">
            <div class="bg-white border p-4 sticky-top" style="top: 90px;">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2">
                        Phòng đang trống
                    </span>
                    <span class="small text-muted"><i class="bi bi-people me-1"></i>Tối đa ${room.maxOccupants} người</span>
                </div>
                <h2 class="fw-bold text-slate-800 mb-1">Phòng ${room.roomNumber}</h2>
                <div class="text-primary fw-bold display-6 mb-3">
                    <fmt:formatNumber value="${room.basePrice}" pattern="#,###" /> <small class="fs-5 text-muted fw-normal">đ/tháng</small>
                </div>

                <hr class="my-3">

                <h6 class="fw-bold mb-3 text-slate-800">Biểu Phí Dịch Vụ Niêm Yết Từ Hệ Thống:</h6>
                <ul class="list-unstyled mb-4">
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted"><i class="bi bi-lightning-charge me-2 text-warning"></i>Tiền điện:</span>
                        <strong><fmt:formatNumber value="${rates.electricityPerKwh}" pattern="#,###" /> đ / kWh</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted"><i class="bi bi-droplet me-2 text-info"></i>Tiền nước:</span>
                        <strong><fmt:formatNumber value="${rates.waterPerM3}" pattern="#,###" /> đ / m³</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted"><i class="bi bi-wifi me-2 text-primary"></i>Internet & Wifi tốc độ cao:</span>
                        <strong><fmt:formatNumber value="${rates.internetFee}" pattern="#,###" /> đ / phòng</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted"><i class="bi bi-trash me-2 text-secondary"></i>Phí vệ sinh & thu gom rác:</span>
                        <strong><fmt:formatNumber value="${rates.trashFee}" pattern="#,###" /> đ / phòng</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2">
                        <span class="text-muted"><i class="bi bi-shield-check me-2 text-success"></i>Tiền đặt cọc hợp đồng:</span>
                        <strong class="text-success"><fmt:formatNumber value="${room.basePrice}" pattern="#,###" /> đ (1 tháng)</strong>
                    </li>
                </ul>

                <!-- Call To Action -->
                <div class="d-grid gap-2">
                    <button type="button" class="btn btn-dark btn-lg fw-bold" data-bs-toggle="modal" data-bs-target="#bookingVisitModal">
                        <i class="bi bi-calendar-check me-2"></i> Đặt lịch xem phòng & Giữ phòng
                    </button>
                    <c:if test="${sessionScope.currentUser == null}">
                        <a href="${pageContext.request.contextPath}/guest/register" class="btn btn-outline-secondary">
                            <i class="bi bi-person-plus me-1"></i> Tạo tài khoản khách thuê
                        </a>
                    </c:if>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modal: Đặt lịch hẹn xem phòng & Yêu cầu giữ phòng (Gửi trực tiếp về Dashboard Chủ trọ) -->
<div class="modal fade" id="bookingVisitModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/guest/rooms/book-visit" method="post">
                <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}" />
                <input type="hidden" name="roomId" value="${room.roomId}" />
                <div class="modal-header border-bottom">
                    <div>
                        <h5 class="modal-title fw-bold">Đặt Lịch Xem & Giữ Phòng ${room.roomNumber}</h5>
                        <small class="text-muted">Giá thuê: <fmt:formatNumber value="${room.basePrice}" pattern="#,###" /> đ/tháng &mdash; Tiền cọc: <fmt:formatNumber value="${room.basePrice}" pattern="#,###" /> đ</small>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="bg-light p-3 border mb-3">
                        <div class="fw-bold text-slate-800 mb-1"><i class="bi bi-building-check me-2 text-primary"></i>Thông tin Ban Quản Lý NhaTroSmart</div>
                        <div class="small text-slate-700">Chủ nhà trọ: <strong>Chủ Nhà Trọ (0901 234 567)</strong></div>
                        <div class="small text-muted">Sau khi xác nhận, lịch hẹn sẽ hiển thị ngay trên Bảng điều khiển của Chủ trọ để ưu tiên giữ phòng cho bạn.</div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Họ và tên của bạn <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="guestName" id="visitName"
                               value="<c:out value='${sessionScope.currentUser != null ? sessionScope.currentUser.fullName : ""}'/>"
                               placeholder="Nhập họ tên của bạn" required>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Số điện thoại (10 số) <span class="text-danger">*</span></label>
                            <input type="tel" class="form-control" name="guestPhone" id="visitPhone"
                                   value="<c:out value='${sessionScope.currentUser != null ? sessionScope.currentUser.phone : ""}'/>"
                                   pattern="0[0-9]{9}" placeholder="0912345678" required>
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Ngày hẹn xem / dọn vào <span class="text-danger">*</span></label>
                            <input type="date" class="form-control" name="visitDate" id="visitDate" required>
                        </div>
                    </div>
                </div>
                <div class="modal-footer border-top d-flex justify-content-between">
                    <a href="tel:0901234567" class="btn btn-outline-primary">
                        <i class="bi bi-telephone-fill me-1"></i>Gọi 0901 234 567
                    </a>
                    <button type="submit" class="btn btn-dark fw-semibold">
                        <i class="bi bi-send-check me-1"></i>Gửi lịch hẹn cho Chủ trọ
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function goToSlide(index, thumbEl) {
        const carouselEl = document.getElementById('roomCarousel');
        if (carouselEl && window.bootstrap) {
            const carousel = bootstrap.Carousel.getOrCreateInstance(carouselEl);
            carousel.to(index);
        }
        document.querySelectorAll('.thumb-selector').forEach(el => el.classList.remove('active'));
        if (thumbEl) thumbEl.classList.add('active');
    }

    function confirmBookingVisit() {
        const alertBox = document.getElementById('visitConfirmAlert');
        alertBox.classList.remove('d-none');
    }

    document.addEventListener("DOMContentLoaded", function () {
        const basePrice = ${room.basePrice != null ? room.basePrice : 0};
        const elecRate = ${rates.electricityPerKwh != null ? rates.electricityPerKwh : 3500};
        const waterRate = ${rates.waterPerM3 != null ? rates.waterPerM3 : 25000};
        const fixedService = ${(rates.internetFee != null ? rates.internetFee : 100000) + (rates.trashFee != null ? rates.trashFee : 50000)};

        const elecRange = document.getElementById('estElecRange');
        const waterRange = document.getElementById('estWaterRange');
        const elecLabel = document.getElementById('estElecLabel');
        const waterLabel = document.getElementById('estWaterLabel');
        const breakdownText = document.getElementById('estBreakdownText');
        const totalDisplay = document.getElementById('estGrandTotalDisplay');

        const fmt = new Intl.NumberFormat('vi-VN');

        function updateCalculation() {
            const kwh = parseInt(elecRange.value) || 0;
            const m3 = parseInt(waterRange.value) || 0;
            const eFee = kwh * elecRate;
            const wFee = m3 * waterRate;
            const grandTotal = basePrice + eFee + wFee + fixedService;

            elecLabel.textContent = kwh + " kWh (" + fmt.format(eFee) + " đ)";
            waterLabel.textContent = m3 + " m³ (" + fmt.format(wFee) + " đ)";
            breakdownText.textContent =
                "Phòng " + fmt.format(basePrice) + "đ + Điện " + fmt.format(eFee) + "đ + Nước " + fmt.format(wFee) + "đ + Dịch vụ " + fmt.format(fixedService) + "đ";
            totalDisplay.textContent = fmt.format(grandTotal) + " đ / tháng";
        }

        if (elecRange && waterRange) {
            elecRange.addEventListener('input', updateCalculation);
            waterRange.addEventListener('input', updateCalculation);
            updateCalculation();
        }

        const visitDate = document.getElementById('visitDate');
        if (visitDate && !visitDate.value) {
            visitDate.value = new Date().toISOString().split('T')[0];
        }
    });
</script>

<jsp:include page="/WEB-INF/views/shared/client-footer.jsp" />
