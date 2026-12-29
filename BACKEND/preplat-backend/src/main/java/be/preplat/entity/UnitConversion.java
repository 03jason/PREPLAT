package be.preplat.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(
        name = "unit_conversion",
        uniqueConstraints = {
                @UniqueConstraint(name = "uq_source_system", columnNames = {"source_unit", "system_origin"})
        }
)
@Getter
@Setter
@NoArgsConstructor
public class UnitConversion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "source_unit", nullable = false, length = 30)
    private String sourceUnit;

    @Column(name = "target_unit", nullable = false, length = 30)
    private String targetUnit;

    @Column(name = "conversion_factor", nullable = false, precision = 10, scale = 4)
    private BigDecimal conversionFactor;

    @Column(name = "system_origin", nullable = false, length = 10)
    private String systemOrigin = "METRIC";
}