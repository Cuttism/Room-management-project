<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>403 - Không Có Quyền Truy Cập | NhaTroSmart</title>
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
            border-top: 4px solid #dc2626;
            padding: 2.5rem;
        }
    </style>
</head>
<body>
    <div class="error-box shadow-sm text-center mx-3">
        <div class="text-danger mb-3" style="font-size: 3rem;">
            <i class="bi bi-shield-lock-fill"></i>
        </div>
        <h1 class="display-5 fw-bold text-dark mb-1">403</h1>
        <h5 class="fw-semibold text-danger mb-3">Truy cập bị từ chối</h5>
        <p class="text-muted mb-4">
            Bạn không có quyền truy cập vào trang hoặc thao tác vừa yêu cầu. Nếu phiên làm việc đã hết hạn, vui lòng đăng nhập lại.
        </p>
        <div class="d-flex justify-content-center gap-2 flex-wrap">
            <a href="${pageContext.request.contextPath}/guest/rooms" class="btn btn-primary px-4">
                <i class="bi bi-house-door me-1"></i>Trang chủ
            </a>
            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-secondary px-4">
                <i class="bi bi-box-arrow-in-right me-1"></i>Đăng nhập
            </a>
        </div>
    </div>
</body>
</html>
