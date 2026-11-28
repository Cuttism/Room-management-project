<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/WEB-INF/views/shared/header.jsp">
    <jsp:param name="pageTitle" value="Quản Lý Danh Sách & Sơ Đồ Phòng" />
</jsp:include>
<jsp:include page="/WEB-INF/views/shared/sidebar.jsp">
    <jsp:param name="activeMenu" value="rooms" />
    <jsp:param name="pageTitle" value="Sơ Đồ Phòng Trực Quan & Danh Sách Phòng" />
</jsp:include>

<style>
    .room-floor-tile {
        background: #ffffff;
        border: 1px solid #e2e8f0;
        border-radius: 0.75rem;
        overflow: hidden;
        transition: transform 0.18s ease, border-color 0.18s ease;
    }
    .room-floor-tile:hover {
        transform: translateY(-2px);
    }
    .room-floor-tile.tile-available {
        border-top: 4px solid #16a34a;
    }
    .room-floor-tile.tile-occupied {
        border-top: 4px solid #2563eb;
    }
    .room-floor-tile.tile-maintenance {
        border-top: 4px solid #d97706;
    }
    .filter-pill-btn.active {
        background-color: #0f172a;
        color: #ffffff;
        border-color: #0f172a;
    }
</style>

<!-- Header Action & View Mode Toggle Row -->
<div class="d-flex flex-column flex-lg-row justify-content-between align-items-start align-items-lg-center gap-3 mb-4">
    <div>
        <h5 class="fw-bold mb-1 text-slate-800">Sơ Đồ & Quản Lý Phòng Trọ</h5>
        <span class="text-muted small">Theo dõi trực quan khách đang ở từng phòng, trạng thái lấp đầy theo tầng và thao tác ký hợp đồng nhanh</span>
    </div>
    <div class="d-flex flex-wrap align-items-center gap-2">
        <div class="btn-group btn-group-sm bg-white p-1 rounded-3 border" role="group">
            <button type="button" class="btn btn-primary fw-medium" id="btnGridView" onclick="switchRoomView('grid')">
                <i class="bi bi-grid-3x3-gap-fill me-1"></i>Sơ đồ phòng
            </button>
            <button type="button" class="btn btn-light fw-medium" id="btnTableView" onclick="switchRoomView('table')">
                <i class="bi bi-table me-1"></i>Danh sách bảng
            </button>
        </div>
        <a href="${pageContext.request.contextPath}/admin/rooms/create" class="btn btn-primary d-flex align-items-center gap-2">
            <i class="bi bi-plus-lg"></i>
            <span>Thêm phòng mới</span>
        </a>
    </div>
</div>

<!-- Filter Bar by Status & Floor -->
<div class="card-custom p-3 mb-4 d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3">
    <div class="d-flex flex-wrap gap-2" id="statusFilterGroup">
        <button type="button" class="btn btn-sm btn-outline-secondary filter-pill-btn active" data-status="ALL" onclick="filterRoomsByStatus('ALL', this)">
            Tất cả (${rooms.size()})
        </button>
        <button type="button" class="btn btn-sm btn-outline-success filter-pill-btn" data-status="AVAILABLE" onclick="filterRoomsByStatus('AVAILABLE', this)">
            <i class="bi bi-check-circle-fill me-1"></i>Còn trống
        </button>
        <button type="button" class="btn btn-sm btn-outline-primary filter-pill-btn" data-status="OCCUPIED" onclick="filterRoomsByStatus('OCCUPIED', this)">
            <i class="bi bi-person-fill me-1"></i>Đang thuê
        </button>
        <button type="button" class="btn btn-sm btn-outline-warning filter-pill-btn" data-status="MAINTENANCE" onclick="filterRoomsByStatus('MAINTENANCE', this)">
            <i class="bi bi-tools me-1"></i>Đang sửa chữa
        </button>
    </div>
    <div class="d-flex align-items-center gap-2">
        <span class="small text-muted fw-semibold">Lọc theo tầng:</span>
        <select class="form-select form-select-sm" style="width: 150px;" id="floorSelectFilter" onchange="applyRoomFilters()">
            <option value="ALL">Tất cả các tầng</option>
            <option value="P1">Tầng 1 (P1xx)</option>
            <option value="P2">Tầng 2 (P2xx)</option>
            <option value="P3">Tầng 3 (P3xx)</option>
            <option value="P4">Tầng 4 (P4xx)</option>
        </select>
    </div>
</div>

<!-- Notification messages -->
<c:if test="${param.msg == 'CreatedSuccessfully'}">
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        <i class="bi bi-check-circle me-2"></i>Thêm phòng trọ mới thành công!
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${param.msg == 'UpdatedSuccessfully'}">
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        <i class="bi bi-check-circle me-2"></i>Cập nhật thông tin phòng thành công!
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${param.msg == 'DeletedSuccessfully'}">
    <div class="alert alert-warning alert-dismissible fade show" role="alert">
        <i class="bi bi-trash me-2"></i>Đã xóa (Soft Delete) phòng thành công!
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${param.error == 'RoomOccupiedCannotDelete'}">
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        <i class="bi bi-exclamation-triangle-fill me-2"></i><strong>Bị chặn bởi ràng buộc hợp đồng:</strong> Không thể xóa phòng này vì đang có hợp đồng thuê còn hiệu lực (ACTIVE). Vui lòng thanh lý hợp đồng trước khi xóa phòng!
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${param.error == 'RoomNotFound'}">
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        <i class="bi bi-exclamation-circle me-2"></i>Không tìm thấy thông tin phòng trọ yêu cầu!
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<!-- VIEW 1: VISUAL FLOOR PLAN GRID (Default like Lozido / iTro) -->
<div id="roomGridView" class="row g-3 mb-4">
    <c:forEach items="${rooms}" var="r">
        <c:set var="activeContract" value="${roomContractMap[r.roomId]}" />
        <c:set var="tileClass" value="${r.status == 'AVAILABLE' ? 'tile-available' : (r.status == 'OCCUPIED' ? 'tile-occupied' : 'tile-maintenance')}" />

        <div class="col-12 col-md-6 col-lg-4 col-xl-3 room-filter-item"
             data-status="${r.status}"
             data-room="${r.roomNumber}">
            <div class="room-floor-tile ${tileClass} h-100 d-flex flex-column justify-content-between p-3">
                <div>
                    <!-- Top Header: Room Number + Status Badge -->
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <div class="d-flex align-items-center gap-2">
                            <span class="fw-bold fs-5 text-slate-800">P.${r.roomNumber}</span>
                            <span class="small text-muted">(<i class="bi bi-people"></i> ${r.maxOccupants})</span>
                        </div>
                        <c:choose>
                            <c:when test="${r.status == 'AVAILABLE'}">
                                <span class="badge bg-success bg-opacity-10 text-success border border-success-subtle">Còn trống</span>
                            </c:when>
                            <c:when test="${r.status == 'OCCUPIED'}">
                                <span class="badge bg-primary bg-opacity-10 text-primary border border-primary-subtle">Đang ở</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge bg-warning bg-opacity-10 text-warning border border-warning-subtle">Bảo trì</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <!-- Thumbnail + Price -->
                    <div class="d-flex align-items-center gap-3 mb-3 pb-2 border-bottom">
                        <c:choose>
                            <c:when test="${not empty r.images}">
                                <img src="${pageContext.request.contextPath}/${r.images[0].imageUrl}"
                                     alt="P.${r.roomNumber}"
                                     class="rounded object-fit-cover border"
                                     style="width: 64px; height: 48px;">
                            </c:when>
                            <c:otherwise>
                                <div class="rounded bg-light d-flex align-items-center justify-content-center text-muted border"
                                     style="width: 64px; height: 48px;">
                                    <i class="bi bi-image"></i>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <div>
                            <div class="fw-bold text-primary fs-6">
                                <fmt:formatNumber value="${r.basePrice}" pattern="#,###" /> đ
                            </div>
                            <small class="text-muted">Giá thuê / tháng</small>
                        </div>
                    </div>

                    <!-- Tenant Info or Vacancy Callout -->
                    <c:choose>
                        <c:when test="${r.status == 'OCCUPIED' and activeContract != null}">
                            <div class="bg-light rounded-3 p-2 mb-3 border">
                                <div class="small text-muted">Khách đang thuê (#HD-${activeContract.contractId}):</div>
                                <div class="fw-semibold text-slate-800 text-truncate">
                                    <i class="bi bi-person-check-fill text-primary me-1"></i><c:out value="${activeContract.user.fullName}" />
                                </div>
                                <div class="small text-muted d-flex justify-content-between mt-1">
                                    <span><i class="bi bi-telephone me-1"></i>${activeContract.user.phone}</span>
                                    <span>Hạn: ${activeContract.endDate}</span>
                                </div>
                            </div>
                        </c:when>
                        <c:when test="${r.status == 'AVAILABLE'}">
                            <div class="bg-success bg-opacity-10 rounded-3 p-2 mb-3 border border-success-subtle">
                                <div class="small text-success fw-semibold">
                                    <i class="bi bi-door-open me-1"></i>Phòng sẵn sàng đón khách
                                </div>
                                <div class="small text-muted text-truncate mt-1">
                                    ${not empty r.amenities ? r.amenities : 'Đầy đủ tiện ích cơ bản'}
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="bg-warning bg-opacity-10 rounded-3 p-2 mb-3 border border-warning-subtle">
                                <div class="small text-warning-emphasis fw-semibold">
                                    <i class="bi bi-wrench-adjustable me-1"></i>Đang bảo trì thiết bị
                                </div>
                                <div class="small text-muted text-truncate mt-1">Tạm ngưng nhận hợp đồng mới</div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Bottom Quick Actions -->
                <div class="d-flex justify-content-between align-items-center pt-2 border-top gap-1">
                    <c:choose>
                        <c:when test="${r.status == 'AVAILABLE'}">
                            <a href="${pageContext.request.contextPath}/admin/contracts/create?roomId=${r.roomId}"
                               class="btn btn-sm btn-success fw-medium flex-grow-1">
                                <i class="bi bi-file-earmark-plus me-1"></i>Ký hợp đồng
                            </a>
                        </c:when>
                        <c:when test="${r.status == 'OCCUPIED' and activeContract != null}">
                            <a href="${pageContext.request.contextPath}/admin/contracts/terminate?id=${activeContract.contractId}"
                               class="btn btn-sm btn-outline-danger flex-grow-1" title="Thanh lý hợp đồng">
                                <i class="bi bi-box-arrow-right me-1"></i>Thanh lý
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/admin/tickets"
                               class="btn btn-sm btn-outline-warning flex-grow-1">
                                <i class="bi bi-tools me-1"></i>Xem phiếu sửa
                            </a>
                        </c:otherwise>
                    </c:choose>

                    <a href="${pageContext.request.contextPath}/admin/rooms/edit?id=${r.roomId}"
                       class="btn btn-sm btn-outline-secondary" title="Chỉnh sửa phòng">
                        <i class="bi bi-pencil"></i>
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/rooms/delete?id=${r.roomId}"
                       class="btn btn-sm btn-outline-danger"
                       onclick="return confirm('Bạn có chắc chắn muốn xóa phòng ${r.roomNumber}?');"
                       title="Xóa phòng">
                        <i class="bi bi-trash"></i>
                    </a>
                </div>
            </div>
        </div>
    </c:forEach>
</div>

<!-- VIEW 2: TABLE LIST VIEW -->
<div class="card-custom d-none" id="roomTableView">
    <div class="table-responsive">
        <table class="table table-custom table-hover align-middle mb-0">
            <thead>
                <tr>
                    <th style="width: 100px;">Hình ảnh</th>
                    <th>Số phòng</th>
                    <th>Giá thuê cơ bản</th>
                    <th>Khách đang thuê</th>
                    <th>Sức chứa</th>
                    <th>Tiện ích nổi bật</th>
                    <th>Trạng thái</th>
                    <th class="text-end" style="width: 160px;">Hành động</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach items="${rooms}" var="r">
                    <c:set var="activeContract" value="${roomContractMap[r.roomId]}" />
                    <tr class="room-filter-item" data-status="${r.status}" data-room="${r.roomNumber}">
                        <td>
                            <c:choose>
                                <c:when test="${not empty r.images}">
                                    <img src="${pageContext.request.contextPath}/${r.images[0].imageUrl}" 
                                         alt="Room ${r.roomNumber}" 
                                         class="rounded object-fit-cover shadow-sm" 
                                         style="width: 75px; height: 50px;">
                                </c:when>
                                <c:otherwise>
                                    <div class="rounded bg-light d-flex align-items-center justify-content-center text-muted border" 
                                         style="width: 75px; height: 50px;">
                                        <i class="bi bi-image fs-5"></i>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <strong class="text-slate-800 fs-6">Phòng ${r.roomNumber}</strong>
                            <div class="text-muted small">${r.images.size()} hình ảnh</div>
                        </td>
                        <td class="fw-bold text-primary">
                            <fmt:formatNumber value="${r.basePrice}" pattern="#,###" /> <small>đ/tháng</small>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${activeContract != null}">
                                    <div class="fw-medium text-slate-800"><c:out value="${activeContract.user.fullName}" /></div>
                                    <small class="text-muted">${activeContract.user.phone}</small>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-muted small">&mdash; Chưa có khách &mdash;</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <i class="bi bi-person text-secondary me-1"></i>${r.maxOccupants} người
                        </td>
                        <td>
                            <span class="text-truncate d-inline-block small text-muted" style="max-width: 220px;">
                                ${not empty r.amenities ? r.amenities : "Chưa cập nhật"}
                            </span>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${r.status == 'AVAILABLE'}">
                                    <span class="badge bg-success bg-opacity-10 text-success badge-status">
                                        <i class="bi bi-check-circle-fill me-1"></i>Còn trống
                                    </span>
                                </c:when>
                                <c:when test="${r.status == 'OCCUPIED'}">
                                    <span class="badge bg-primary bg-opacity-10 text-primary badge-status">
                                        <i class="bi bi-person-fill me-1"></i>Đang thuê
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-warning bg-opacity-10 text-warning badge-status">
                                        <i class="bi bi-tools me-1"></i>Đang sửa chữa
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end">
                            <div class="btn-group btn-group-sm">
                                <c:if test="${r.status == 'AVAILABLE'}">
                                    <a href="${pageContext.request.contextPath}/admin/contracts/create?roomId=${r.roomId}"
                                       class="btn btn-outline-success" title="Ký hợp đồng mới">
                                        <i class="bi bi-file-earmark-plus"></i>
                                    </a>
                                </c:if>
                                <a href="${pageContext.request.contextPath}/admin/rooms/edit?id=${r.roomId}" 
                                   class="btn btn-outline-secondary" title="Chỉnh sửa">
                                    <i class="bi bi-pencil"></i>
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/rooms/delete?id=${r.roomId}" 
                                   class="btn btn-outline-danger" 
                                   onclick="return confirm('Bạn có chắc chắn muốn xóa phòng ${r.roomNumber}?');" 
                                   title="Xóa phòng">
                                    <i class="bi bi-trash"></i>
                                </a>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<script>
    let currentStatusFilter = 'ALL';

    function switchRoomView(mode) {
        const gridView = document.getElementById('roomGridView');
        const tableView = document.getElementById('roomTableView');
        const btnGrid = document.getElementById('btnGridView');
        const btnTable = document.getElementById('btnTableView');

        if (mode === 'table') {
            gridView.classList.add('d-none');
            tableView.classList.remove('d-none');
            btnTable.className = 'btn btn-primary fw-medium';
            btnGrid.className = 'btn btn-light fw-medium';
        } else {
            tableView.classList.add('d-none');
            gridView.classList.remove('d-none');
            btnGrid.className = 'btn btn-primary fw-medium';
            btnTable.className = 'btn btn-light fw-medium';
        }
    }

    function filterRoomsByStatus(status, btnEl) {
        currentStatusFilter = status;
        document.querySelectorAll('#statusFilterGroup .filter-pill-btn').forEach(b => b.classList.remove('active'));
        if (btnEl) btnEl.classList.add('active');
        applyRoomFilters();
    }

    function applyRoomFilters() {
        const floorPrefix = document.getElementById('floorSelectFilter').value;
        document.querySelectorAll('.room-filter-item').forEach(el => {
            const st = el.getAttribute('data-status');
            const rm = (el.getAttribute('data-room') || '').toUpperCase();
            const matchStatus = (currentStatusFilter === 'ALL' || st === currentStatusFilter);
            const matchFloor = (floorPrefix === 'ALL' || rm.startsWith(floorPrefix));
            el.classList.toggle('d-none', !(matchStatus && matchFloor));
        });
    }
</script>

<jsp:include page="/WEB-INF/views/shared/footer.jsp" />
