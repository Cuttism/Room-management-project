<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/WEB-INF/views/shared/client-header.jsp">
    <jsp:param name="pageTitle" value="NhaTroSmart - Không Gian Sống Tiện Nghi & Minh Bạch" />
    <jsp:param name="activeNav" value="rooms" />
</jsp:include>

<style>
    .editorial-hero {
        background-color: #0f172a;
        color: #f8fafc;
        padding: 4.5rem 0 3.75rem 0;
        border-bottom: 1px solid #1e293b;
    }
    .editorial-headline {
        font-size: clamp(2rem, 4.2vw, 3.25rem);
        font-weight: 800;
        letter-spacing: -0.03em;
        line-height: 1.08;
        color: #ffffff;
    }
    .editorial-stat-box {
        background-color: #1e293b;
        padding: 1.25rem 1.5rem;
        border-left: 3px solid #2563eb;
    }
    .filter-shell {
        background-color: #ffffff;
        border: 1px solid #cbd5e1;
        padding: 1.25rem;
    }
    .arch-room-card {
        background: #ffffff;
        border: 1px solid #cbd5e1;
        transition: transform 0.2s ease, border-color 0.2s ease;
    }
    .arch-room-card:hover {
        transform: translateY(-3px);
        border-color: #0f172a;
    }
    .arch-room-img {
        height: 225px;
        width: 100%;
        object-fit: cover;
        display: block;
    }
    .floor-tag {
        background-color: #0f172a;
        color: #ffffff;
        font-size: 0.75rem;
        font-weight: 600;
        padding: 0.35rem 0.75rem;
    }
</style>

<!-- Asymmetric Editorial Hero Section (No gradients, flat architectural tone) -->
<section class="editorial-hero mb-5">
    <div class="container">
        <div class="row align-items-end g-4 mb-4">
            <div class="col-12 col-lg-8">
                <h1 class="editorial-headline mb-3">
                    Phòng trọ chuẩn mực, minh bạch từng chỉ số điện nước.
                </h1>
                <p class="fs-5 text-secondary mb-0" style="max-width: 62ch; color: #cbd5e1 !important;">
                    Toàn bộ phòng được trang bị sẵn nội thất, khóa vân tay 24/7, hợp đồng điện tử rõ ràng và tra cứu hóa đơn VietQR trực tuyến hàng tháng.
                </p>
            </div>
            <div class="col-12 col-lg-4">
                <div class="row g-2">
                    <div class="col-6">
                        <div class="editorial-stat-box">
                            <div class="fs-3 fw-bold text-white">${rooms.size()}</div>
                            <div class="small" style="color: #94a3b8;">Phòng trống hiện tại</div>
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="editorial-stat-box">
                            <div class="fs-3 fw-bold text-white">
                                <fmt:formatNumber value="${rates.electricityPerKwh}" pattern="#,###" />đ
                            </div>
                            <div class="small" style="color: #94a3b8;">Giá điện niêm yết / kWh</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Structured Search & Floor/Area/Price Filter Bar -->
        <form action="${pageContext.request.contextPath}/guest/rooms/search" method="get" class="filter-shell text-dark mt-4">
            <div class="row g-2 align-items-center">
                <div class="col-12 col-md-3">
                    <label class="form-label small fw-bold text-slate-700 mb-1">Từ khóa tiện ích / Số phòng</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light border-end-0"><i class="bi bi-search"></i></span>
                        <input type="text" class="form-control border-start-0" name="keyword" value="<c:out value='${param.keyword}'/>" placeholder="Máy lạnh, ban công, P101..." />
                    </div>
                </div>
                <div class="col-6 col-md-2">
                    <label class="form-label small fw-bold text-slate-700 mb-1">Khu vực Tầng</label>
                    <select class="form-select" name="floor">
                        <option value="">Tất cả các tầng</option>
                        <option value="1" ${param.floor == '1' ? 'selected' : ''}>Tầng 1 (Khu A)</option>
                        <option value="2" ${param.floor == '2' ? 'selected' : ''}>Tầng 2 (Khu A)</option>
                        <option value="3" ${param.floor == '3' ? 'selected' : ''}>Tầng 3 (Khu B)</option>
                        <option value="4" ${param.floor == '4' ? 'selected' : ''}>Tầng 4 (Studio)</option>
                    </select>
                </div>
                <div class="col-6 col-md-2">
                    <label class="form-label small fw-bold text-slate-700 mb-1">Diện tích</label>
                    <select class="form-select" name="minArea">
                        <option value="">Mọi diện tích</option>
                        <option value="20" ${param.minArea == '20' ? 'selected' : ''}>Từ 20 m² trở lên</option>
                        <option value="25" ${param.minArea == '25' ? 'selected' : ''}>Từ 25 m² trở lên</option>
                        <option value="30" ${param.minArea == '30' ? 'selected' : ''}>Từ 30 m² (Studio)</option>
                    </select>
                </div>
                <div class="col-6 col-md-3">
                    <label class="form-label small fw-bold text-slate-700 mb-1">Ngân sách tối đa</label>
                    <select class="form-select" name="maxPrice">
                        <option value="">Mọi mức giá</option>
                        <option value="3500000" ${param.maxPrice == '3500000' ? 'selected' : ''}>Dưới 3.500.000 đ/tháng</option>
                        <option value="4500000" ${param.maxPrice == '4500000' ? 'selected' : ''}>Dưới 4.500.000 đ/tháng</option>
                        <option value="5500000" ${param.maxPrice == '5500000' ? 'selected' : ''}>Dưới 5.500.000 đ/tháng</option>
                    </select>
                </div>
                <div class="col-6 col-md-2 d-grid align-self-end">
                    <button type="submit" class="btn btn-dark fw-semibold py-2">
                        Lọc phòng ngay
                    </button>
                </div>
            </div>
        </form>
    </div>
</section>

<!-- Main Rooms Listing -->
<div class="container pb-5">
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>${errorMessage}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <div class="d-flex flex-column flex-sm-row justify-content-between align-items-start align-items-sm-end pb-3 mb-4 border-bottom">
        <div>
            <h2 class="fw-bold mb-1 text-slate-800">Danh Sách Phòng Sẵn Sàng Bàn Giao</h2>
            <p class="text-muted mb-0">Giá niêm yết công khai, đặt cọc đúng 1 tháng tiền phòng, không phát sinh chi phí ẩn</p>
        </div>
        <c:if test="${not empty param.keyword or not empty param.floor or not empty param.maxPrice or not empty param.minArea}">
            <a href="${pageContext.request.contextPath}/guest/rooms" class="btn btn-sm btn-outline-secondary mt-2 mt-sm-0">
                Xóa bộ lọc tìm kiếm
            </a>
        </c:if>
    </div>

    <!-- Room Cards Grid -->
    <div class="row g-4">
        <c:forEach items="${rooms}" var="r">
            <div class="col-12 col-md-6 col-lg-4">
                <article class="arch-room-card h-100 d-flex flex-column">
                    <!-- Image -->
                    <div class="position-relative">
                        <c:choose>
                            <c:when test="${not empty r.images}">
                                <img src="${pageContext.request.contextPath}/${r.images[0].imageUrl}" class="arch-room-img" alt="Phòng ${r.roomNumber}">
                            </c:when>
                            <c:otherwise>
                                <div class="arch-room-img bg-light d-flex align-items-center justify-content-center text-muted">
                                    <i class="bi bi-image fs-1"></i>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <span class="position-absolute top-0 start-0 m-3 floor-tag">
                            Phòng ${r.roomNumber}
                        </span>
                        <span class="position-absolute top-0 end-0 m-3 badge bg-success">
                            Sẵn sàng ở ngay
                        </span>
                    </div>

                    <!-- Content -->
                    <div class="p-4 d-flex flex-column flex-grow-1">
                        <div class="d-flex justify-content-between align-items-baseline mb-2 pb-2 border-bottom">
                            <div>
                                <span class="text-muted small">Giá thuê niêm yết</span>
                                <div class="text-primary fw-bold fs-4">
                                    <fmt:formatNumber value="${r.basePrice}" pattern="#,###" /> <small class="fs-6 text-muted fw-normal">đ/tháng</small>
                                </div>
                            </div>
                            <div class="text-end small text-muted">
                                <div><i class="bi bi-aspect-ratio me-1"></i>Diện tích <strong>~${r.area} m²</strong></div>
                                <div><i class="bi bi-people-fill me-1"></i>Tối đa <strong>${r.maxOccupants} người</strong></div>
                            </div>
                        </div>

                        <!-- Amenities -->
                        <div class="d-flex flex-wrap gap-1 mb-3">
                            <c:forEach items="${r.amenities.split(',')}" var="amenity">
                                <span class="badge-amenity"><c:out value="${amenity.trim()}" /></span>
                            </c:forEach>
                        </div>

                        <p class="text-slate-700 small mb-4 flex-grow-1" style="line-height: 1.6;">
                            <c:out value="${not empty r.description ? r.description : 'Phòng trọ thoáng mát, sạch sẽ, khóa vân tay an ninh 24/7 và giờ giấc tự do.'}" />
                        </p>

                        <!-- Action Button -->
                        <a href="${pageContext.request.contextPath}/guest/rooms/${r.roomId}" class="btn btn-dark w-100 fw-semibold mt-auto py-2">
                            Xem chi tiết & Tính thử chi phí <i class="bi bi-arrow-right ms-1"></i>
                        </a>
                    </div>
                </article>
            </div>
        </c:forEach>

        <c:if test="${empty rooms}">
            <div class="col-12 text-center py-5 border bg-white">
                <i class="bi bi-door-closed fs-1 text-muted mb-3 d-block"></i>
                <h5 class="fw-bold text-slate-800">Không tìm thấy phòng trống khớp với bộ lọc hiện tại</h5>
                <p class="text-muted small mb-3">Bạn có thể mở rộng mức giá hoặc xem toàn bộ các tầng khác trong tòa nhà.</p>
                <a href="${pageContext.request.contextPath}/guest/rooms" class="btn btn-dark px-4">Xem tất cả phòng trống</a>
            </div>
        </c:if>
    </div>
</div>

<jsp:include page="/WEB-INF/views/shared/client-footer.jsp" />
