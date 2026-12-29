package be.preplat.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "ingredient")
@Getter
@Setter
@NoArgsConstructor
public class Ingredient {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "standard_name", nullable = false, length = 150)
    private String standardName;

    @Column(name = "category", length = 50)
    private String category;

    @Column(name = "off_barcode", length = 50)
    private String offBarcode;

    @Column(name = "calories_per_100g", precision = 6, scale = 2)
    private BigDecimal caloriesPer100g = BigDecimal.ZERO;

    @Column(name = "proteins_per_100g", precision = 6, scale = 2)
    private BigDecimal proteinsPer100g = BigDecimal.ZERO;

    @Column(name = "carbs_per_100g", precision = 6, scale = 2)
    private BigDecimal carbsPer100g = BigDecimal.ZERO;

    @Column(name = "fats_per_100g", precision = 6, scale = 2)
    private BigDecimal fatsPer100g = BigDecimal.ZERO;

    @Column(name = "is_custom", nullable = false)
    private Boolean isCustom = false;

    @Column(name = "created_by_user_id")
    private Long createdByUserId;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private LocalDateTime createdAt;
}