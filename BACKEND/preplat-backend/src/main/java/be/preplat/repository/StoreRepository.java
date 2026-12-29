package be.preplat.repository;

import be.preplat.entity.Store;
import org.springframework.data.jpa.repository.JpaRepository;

public interface StoreRepository extends JpaRepository<Store, Long> {
    // Rien à écrire pour l'instant : Spring Data JPA fournit déjà
    // findAll(), findById(), save(), deleteById(), etc.
}