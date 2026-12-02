<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - Không Tìm Thấy Trang | NhaTroSmart</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        *, *::before, *::after { border-radius: 0 !important; }
        body {
            background-color: #f8fafc;
            color: #1e293b;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
        }
        .error-box {
            max-width: 520px;
            width: 100%;
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-top: 4px solid #2563eb;
            padding: 2.5rem;
        }
    </style>
</head>
<body>
    <div class="error-box shadow-sm text-center mx-3">
        <div class="text-primary mb-3" style="font-size: 3rem;">
            <i class="bi bi-compass"></i>
        </div>
        <h1 class="display-5 fw-bold text-dark mb-1">404</h1>
        <h5 class="fw-semibold text-primary mb-3">Không tìm thấy trang</h5>
        <p class="text-muted mb-4">
            Đường dẫn bạn yêu cầu không tồn tại hoặc đã bị di chuyển. Vui lòng kiểm tra lại địa chỉ URL hoặc quay về trang chính.
        </p>
        <div class="d-flex justify-content-center gap-2 flex-wrap">
            <a href="${pageContext.request.contextPath}/guest/rooms" class="btn btn-primary px-4">
                <i class="bi bi-house-door me-1"></i>Về danh sách phòng
            </a>
            <button type="button" onclick="history.back()" class="btn btn-outline-secondary px-4">
                <i class="bi bi-arrow-left me-1"></i>Quay lại
            </button>
        </div>
    </div>
</body>
</html>
