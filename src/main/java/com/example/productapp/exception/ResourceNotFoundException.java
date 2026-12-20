package com.example.productapp.exception;

// Thrown when a record is not found. Mapped to HTTP 404 in GlobalExceptionHandler.
public class ResourceNotFoundException extends RuntimeException {

    public ResourceNotFoundException(String message) {
        super(message);
    }
}
