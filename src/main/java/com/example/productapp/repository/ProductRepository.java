package com.example.productapp.repository;

import com.example.productapp.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;

// Extending JpaRepository gives us save, findAll, findById, deleteById... with zero code.
public interface ProductRepository extends JpaRepository<Product, Long> {
}
