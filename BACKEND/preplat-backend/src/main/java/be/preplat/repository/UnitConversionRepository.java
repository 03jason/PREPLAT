package be.preplat.repository;

import be.preplat.entity.UnitConversion;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UnitConversionRepository extends JpaRepository<UnitConversion, Long> {
}