<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/WEB-INF/views/shared/client-header.jsp">
    <jsp:param name="pageTitle" value="Hóa Đơn & Thanh Toán Tiền Phòng" />
    <jsp:param name="activeNav" value="invoices" />
</jsp:include>

<div class="container py-5">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold text-slate-800 mb-1">Lịch Sử Hóa Đơn & Phiếu Báo Tiền Phòng</h4>
            <span class="text-muted small">Xem bảng kê chi tiết từng chỉ số điện, nước, phí dịch vụ và thanh toán trực tuyến qua VietQR</span>
        </div>
    </div>

    <!-- Alert / Notice -->
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger mb-4" role="alert">
            <i class="bi bi-exclamation-triangle me-2"></i>${errorMessage}
        </div>
    </c:if>
    <c:if test="${param.msg == 'PaymentInitiated'}">
        <div class="alert alert-warning alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-hourglass-split me-2"></i>Đã ghi nhận yêu cầu thanh toán! Hóa đơn chuyển sang trạng thái <strong>Đang chờ xác nhận</strong>. Chủ trọ sẽ kiểm tra đối soát và phê duyệt cho bạn.
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${param.msg == 'WebhookPaid'}">
        <div class="alert alert-success alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i><strong>Đối soát tự động thành công!</strong> Cổng thanh toán đã gửi phản hồi Webhook và cập nhật trạng thái hóa đơn sang <strong>Đã thanh toán (PAID)</strong>.
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${param.error == 'PaymentFailed'}">
        <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-exclamation-triangle me-2"></i>Không thể xác nhận thanh toán cho hóa đơn này. Vui lòng thử lại!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- Chi tiết hóa đơn khi truy cập trực tiếp GET /customer/invoices/{id} -->
    <c:if test="${not empty selectedInvoice}">
        <c:set var="selUsedE" value="${selectedInvoice.newElec - selectedInvoice.oldElec}" />
        <c:set var="selUsedW" value="${selectedInvoice.newWater - selectedInvoice.oldWater}" />
        <div class="card border-0 shadow-sm mb-4 border-start border-primary border-4">
            <div class="card-header bg-white py-3 px-4 border-bottom d-flex justify-content-between align-items-center">
                <div>
                    <h5 class="fw-bold text-slate-800 mb-0">
                        <i class="bi bi-receipt-cutoff text-primary me-2"></i>Chi Tiết Phiếu Báo Tiền Phòng #INV-${selectedInvoice.invoiceId}
                    </h5>
                    <small class="text-muted">Kỳ thu: Tháng ${selectedInvoice.billingMonth}/${selectedInvoice.billingYear} &mdash; Phòng P.${selectedInvoice.contract.room.roomNumber}</small>
                </div>
                <a href="${pageContext.request.contextPath}/customer/invoices" class="btn btn-sm btn-outline-secondary">
                    <i class="bi bi-x-lg me-1"></i>Đóng chi tiết
                </a>
            </div>
            <div class="card-body p-4">
                <div class="row g-3">
                    <div class="col-md-3">
                        <div class="p-3 bg-light border">
                            <span class="small text-muted d-block">1. Tiền phòng cơ bản</span>
                            <strong class="fs-6 text-slate-800"><fmt:formatNumber value="${selectedInvoice.contract.room.basePrice}" pattern="#,###" /> đ</strong>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="p-3 bg-light border">
                            <span class="small text-muted d-block">2. Tiền điện (${selectedInvoice.oldElec} &rarr; ${selectedInvoice.newElec}: ${selUsedE} kWh)</span>
                            <strong class="fs-6 text-slate-800"><fmt:formatNumber value="${selUsedE * rates.electricityPerKwh}" pattern="#,###" /> đ</strong>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="p-3 bg-light border">
                            <span class="small text-muted d-block">3. Tiền nước (${selectedInvoice.oldWater} &rarr; ${selectedInvoice.newWater}: ${selUsedW} m³)</span>
                            <strong class="fs-6 text-slate-800"><fmt:formatNumber value="${selUsedW * rates.waterPerM3}" pattern="#,###" /> đ</strong>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="p-3 bg-light border">
                            <span class="small text-muted d-block">4. Phí Wifi & Vệ sinh</span>
                            <strong class="fs-6 text-slate-800"><fmt:formatNumber value="${rates.internetFee + rates.trashFee}" pattern="#,###" /> đ</strong>
                        </div>
                    </div>
                </div>
                <div class="d-flex justify-content-between align-items-center mt-3 pt-3 border-top">
                    <div>
                        <span class="text-muted small">Tổng cộng thanh toán:</span>
                        <span class="fs-5 fw-bold text-primary ms-2"><fmt:formatNumber value="${selectedInvoice.totalAmount}" pattern="#,###" /> VNĐ</span>
                    </div>
                    <c:if test="${selectedInvoice.paymentStatus == 'UNPAID'}">
                        <button type="button" class="btn btn-primary btn-sm fw-semibold" data-bs-toggle="modal" data-bs-target="#payModal_${selectedInvoice.invoiceId}">
                            <i class="bi bi-qr-code me-1"></i>Thanh toán ngay
                        </button>
                    </c:if>
                </div>
            </div>
        </div>
    </c:if>

    <div class="row g-4">
        <!-- Bảng danh sách hóa đơn -->
        <div class="col-12 col-lg-8">
            <div class="card border-0 shadow-sm overflow-hidden">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Mã HĐ</th>
                                <th>Kỳ hóa đơn</th>
                                <th>Điện dùng</th>
                                <th>Nước dùng</th>
                                <th>Tổng thanh toán</th>
                                <th>Trạng thái</th>
                                <th class="text-end">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${invoices}" var="inv">
                                <c:set var="usedE" value="${inv.newElec - inv.oldElec}" />
                                <c:set var="usedW" value="${inv.newWater - inv.oldWater}" />
                                <c:set var="elecCost" value="${usedE * rates.electricityPerKwh}" />
                                <c:set var="waterCost" value="${usedW * rates.waterPerM3}" />
                                <tr>
                                    <td class="fw-semibold text-primary">#INV-${inv.invoiceId}</td>
                                    <td><strong>Tháng ${inv.billingMonth}/${inv.billingYear}</strong></td>
                                    <td>
                                        <div>${usedE} kWh</div>
                                        <small class="text-muted">(${inv.oldElec} &rarr; ${inv.newElec})</small>
                                    </td>
                                    <td>
                                        <div>${usedW} m³</div>
                                        <small class="text-muted">(${inv.oldWater} &rarr; ${inv.newWater})</small>
                                    </td>
                                    <td class="fw-bold text-slate-800">
                                        <fmt:formatNumber value="${inv.totalAmount}" pattern="#,###" /> đ
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${inv.paymentStatus == 'PAID'}">
                                                <span class="badge bg-success bg-opacity-10 text-success px-2 py-1">
                                                    <i class="bi bi-check2 me-1"></i>Đã thanh toán
                                                </span>
                                            </c:when>
                                            <c:when test="${inv.paymentStatus == 'PENDING'}">
                                                <span class="badge bg-warning bg-opacity-10 text-warning px-2 py-1 border border-warning-subtle">
                                                    <i class="bi bi-hourglass-split me-1"></i>Đang chờ xác nhận
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger bg-opacity-10 text-danger px-2 py-1">
                                                    <i class="bi bi-clock-history me-1"></i>Chưa thanh toán
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-inline-flex gap-1 align-items-center">
                                            <button type="button" class="btn btn-sm btn-outline-secondary"
                                                    data-bs-toggle="modal" data-bs-target="#custReceiptModal_${inv.invoiceId}">
                                                <i class="bi bi-file-earmark-text me-1"></i>Chi tiết
                                            </button>
                                            <c:if test="${inv.paymentStatus == 'UNPAID'}">
                                                <button type="button" class="btn btn-sm btn-primary fw-medium" 
                                                        data-bs-toggle="modal" data-bs-target="#payModal_${inv.invoiceId}">
                                                    <i class="bi bi-qr-code me-1"></i>Thanh toán
                                                </button>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>

                                <!-- Modal Chi tiết Phiếu báo tiền phòng -->
                                <div class="modal fade" id="custReceiptModal_${inv.invoiceId}" tabindex="-1" aria-hidden="true">
                                    <div class="modal-dialog modal-dialog-centered">
                                        <div class="modal-content border-0 shadow">
                                            <div class="modal-header border-bottom">
                                                <div>
                                                    <h5 class="modal-title fw-bold">Phiếu Báo Tiền Phòng #INV-${inv.invoiceId}</h5>
                                                    <small class="text-muted">Kỳ thu: Tháng ${inv.billingMonth}/${inv.billingYear} &mdash; Phòng P.${inv.contract.room.roomNumber}</small>
                                                </div>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                            </div>
                                            <div class="modal-body p-4">
                                                <table class="table table-sm align-middle mb-0">
                                                    <thead class="table-light">
                                                        <tr>
                                                            <th>Khoản thu</th>
                                                            <th>Diễn giải</th>
                                                            <th class="text-end">Thành tiền</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <tr>
                                                            <td class="fw-medium">1. Tiền phòng</td>
                                                            <td class="small text-muted">Phòng P.${inv.contract.room.roomNumber}</td>
                                                            <td class="text-end fw-semibold">
                                                                <fmt:formatNumber value="${inv.contract.room.basePrice}" pattern="#,###" /> đ
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td class="fw-medium">2. Tiền điện</td>
                                                            <td class="small text-muted">${inv.oldElec} &rarr; ${inv.newElec} (${usedE} kWh &times; <fmt:formatNumber value="${rates.electricityPerKwh}" pattern="#,###" />đ)</td>
                                                            <td class="text-end fw-semibold">
                                                                <fmt:formatNumber value="${elecCost}" pattern="#,###" /> đ
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td class="fw-medium">3. Tiền nước</td>
                                                            <td class="small text-muted">${inv.oldWater} &rarr; ${inv.newWater} (${usedW} m³ &times; <fmt:formatNumber value="${rates.waterPerM3}" pattern="#,###" />đ)</td>
                                                            <td class="text-end fw-semibold">
                                                                <fmt:formatNumber value="${waterCost}" pattern="#,###" /> đ
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td class="fw-medium">4. Internet / Wifi</td>
                                                            <td class="small text-muted">Cố định hàng tháng</td>
                                                            <td class="text-end fw-semibold">
                                                                <fmt:formatNumber value="${rates.internetFee}" pattern="#,###" /> đ
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td class="fw-medium">5. Phí Vệ sinh & Rác</td>
                                                            <td class="small text-muted">Cố định hàng tháng</td>
                                                            <td class="text-end fw-semibold">
                                                                <fmt:formatNumber value="${rates.trashFee}" pattern="#,###" /> đ
                                                            </td>
                                                        </tr>
                                                    </tbody>
                                                    <tfoot class="border-top">
                                                        <tr>
                                                            <th colspan="2" class="pt-3 fs-6">Tổng cộng:</th>
                                                            <th class="text-end pt-3 fs-5 text-primary">
                                                                <fmt:formatNumber value="${inv.totalAmount}" pattern="#,###" /> đ
                                                            </th>
                                                        </tr>
                                                    </tfoot>
                                                </table>
                                            </div>
                                            <div class="modal-footer border-top d-flex justify-content-between">
                                                <button type="button" class="btn btn-outline-secondary btn-sm" onclick="window.print()">
                                                    <i class="bi bi-printer me-1"></i>In phiếu
                                                </button>
                                                <button type="button" class="btn btn-light btn-sm" data-bs-dismiss="modal">Đóng</button>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- Modal Quét mã VietQR -->
                                <div class="modal fade" id="payModal_${inv.invoiceId}" tabindex="-1" aria-hidden="true">
                                    <div class="modal-dialog modal-dialog-centered">
                                        <div class="modal-content border-0 shadow">
                                            <div class="modal-header border-0 pb-0">
                                                <h5 class="modal-title fw-bold">Thanh Toán Hóa Đơn #INV-${inv.invoiceId}</h5>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                            </div>
                                            <div class="modal-body text-center p-4">
                                                <p class="text-muted small mb-3">Mở ứng dụng Ngân hàng (MB, VCB, Techcombank...) hoặc MoMo quét mã QR dưới đây:</p>
                                                
                                                <!-- VietQR Image -->
                                                <div class="border p-3 d-inline-block bg-white shadow-sm mb-3">
                                                    <img src="https://api.vietqr.io/image/970422-0987654321-compact.jpg?amount=${inv.totalAmount}&addInfo=INV%20${inv.invoiceId}" 
                                                         alt="VietQR Payment" class="img-fluid" style="max-width: 250px;">
                                                </div>

                                                <div class="fs-4 fw-bold text-primary mb-2">
                                                    <fmt:formatNumber value="${inv.totalAmount}" pattern="#,###" /> VNĐ
                                                </div>
                                                <div class="small text-muted mb-3">Nội dung chuyển khoản: <code>INV ${inv.invoiceId}</code></div>

                                                <form action="${pageContext.request.contextPath}/customer/invoices/${inv.invoiceId}/pay" method="post" class="text-start">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}" />
                                                    <div class="mb-3">
                                                        <label class="form-label small fw-semibold text-slate-800">Chọn cổng thanh toán trực tuyến:</label>
                                                        <select name="paymentMethod" class="form-select form-select-sm fw-medium">
                                                            <option value="VIETQR" selected>VietQR (Chuyển khoản Ngân hàng 24/7)</option>
                                                            <option value="VNPAY">VNPay QR / Cổng thanh toán VNPay</option>
                                                            <option value="MOMO">Ví điện tử MoMo</option>
                                                        </select>
                                                    </div>
                                                    <div class="d-grid gap-2">
                                                        <button type="submit" class="btn btn-success w-100 py-2 fw-semibold">
                                                            <i class="bi bi-shield-check me-1"></i> Tôi đã hoàn tất chuyển khoản (Chờ đối soát)
                                                        </button>
                                                        <button type="submit" name="autoWebhook" value="true" class="btn btn-outline-primary btn-sm py-2 fw-semibold">
                                                            <i class="bi bi-lightning-charge-fill me-1"></i> Thanh toán & Đối soát tự động ngay (Webhook Callback)
                                                        </button>
                                                    </div>
                                                </form>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>

                            <c:if test="${empty invoices}">
                                <tr>
                                    <td colspan="7" class="text-center py-5 text-muted">
                                        <i class="bi bi-receipt fs-1 d-block mb-2 text-secondary"></i>
                                        Bạn chưa có hóa đơn thu phí nào.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Cột thông tin đơn giá & quy định -->
        <div class="col-12 col-lg-4">
            <div class="card border-0 shadow-sm p-4 mb-4">
                <h6 class="fw-bold text-slate-800 mb-3"><i class="bi bi-sliders text-primary me-2"></i>Đơn Giá Dịch Vụ Đang Áp Dụng</h6>
                <ul class="list-unstyled small mb-0">
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted">Đơn giá Điện:</span>
                        <strong><fmt:formatNumber value="${rates.electricityPerKwh}" pattern="#,###" /> đ / kWh</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted">Đơn giá Nước:</span>
                        <strong><fmt:formatNumber value="${rates.waterPerM3}" pattern="#,###" /> đ / m³</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-muted">Internet / Wifi:</span>
                        <strong><fmt:formatNumber value="${rates.internetFee}" pattern="#,###" /> đ / tháng</strong>
                    </li>
                    <li class="d-flex justify-content-between py-2">
                        <span class="text-muted">Phí vệ sinh & rác:</span>
                        <strong><fmt:formatNumber value="${rates.trashFee}" pattern="#,###" /> đ / tháng</strong>
                    </li>
                </ul>
            </div>

            <div class="card border-0 shadow-sm p-4">
                <h6 class="fw-bold text-slate-800 mb-3"><i class="bi bi-credit-card-2-front text-primary me-2"></i>Hướng Dẫn Thanh Toán</h6>
                <ul class="small text-muted ps-3 mb-0" style="line-height: 1.8;">
                    <li>Hóa đơn tiền phòng được chốt từ ngày 25 đến 30 hàng tháng.</li>
                    <li>Bấm nút <strong>Chi tiết</strong> trên từng hóa đơn để xem bảng kê chỉ số điện nước cũ và mới.</li>
                    <li>Sau khi quét mã VietQR và xác nhận, hóa đơn chuyển sang trạng thái <strong>Đang chờ xác nhận</strong> để chủ trọ đối soát.</li>
                </ul>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/shared/client-footer.jsp" />
