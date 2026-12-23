package com.idolfinder.admin;

public final class AdminException extends RuntimeException {
    private final int status;

    private AdminException(int status, String message) {
        super(message);
        this.status = status;
    }

    public int status() {
        return status;
    }

    public static AdminException badRequest(String message) {
        return new AdminException(400, message);
    }

    public static AdminException unauthorized(String message) {
        return new AdminException(401, message);
    }

    public static AdminException forbidden(String message) {
        return new AdminException(403, message);
    }

    public static AdminException notFound(String message) {
        return new AdminException(404, message);
    }

    public static AdminException conflict(String message) {
        return new AdminException(409, message);
    }

    public static AdminException tooManyRequests(String message) {
        return new AdminException(429, message);
    }

    public static AdminException payloadTooLarge(String message) {
        return new AdminException(413, message);
    }
}
