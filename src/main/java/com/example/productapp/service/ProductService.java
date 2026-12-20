package com.example.productapp.service;

import com.example.productapp.entity.Product;
import com.example.productapp.exception.ResourceNotFoundException;
import com.example.productapp.repository.ProductRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

// Business logic lives here. The controller stays thin.
@Service
public class ProductService {

    private final ProductRepository repository;

    // Constructor injection: the best practice (easy to test, fields can be final).
    public ProductService(ProductRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<Product> getAll() {
        return repository.findAll();
    }

    @Transactional(readOnly = true)
    public Product getById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id " + id));
    }

    @Transactional
    public Product create(Product product) {
        return repository.save(product);
    }

    @Transactional
    public Product update(Long id, Product updated) {
        Product existing = getById(id);          // 404 if missing
        existing.setName(updated.getName());
        existing.setPrice(updated.getPrice());
        existing.setQuantity(updated.getQuantity());
        return repository.save(existing);
    }

    @Transactional
    public void delete(Long id) {
        Product existing = getById(id);          // 404 if missing
        repository.delete(existing);
    }
}
