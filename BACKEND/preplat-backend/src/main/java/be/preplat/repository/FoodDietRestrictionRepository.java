package be.preplat.repository;

import be.preplat.entity.FoodDietRestriction;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FoodDietRestrictionRepository extends JpaRepository<FoodDietRestriction, Long> {
}