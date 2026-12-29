package be.preplat.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "store_product")
@Getter
@Setter
@NoArgsConstructor
public class StoreProduct {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "store_id", nullable = false)
    private Store store;

    /*
    * @ManyToOne(fetch = FetchType.LAZY) =>Plusieurs produits appartiennent à un même Store (Colruyt) et à un même Ingredient (Farine).
    * LAZY évite à Hibernate de charger inutilement tout le magasin/ingrédient tant que tu n'y accèdes pas dans ton code
    * */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ingredient_id", nullable = false)
    private Ingredient ingredient;

    @Column(name = "product_name", nullable = false, length = 200)
    private String productName;

    @Column(name = "brand", length = 100)
    private String brand;

    @Enumerated(EnumType.STRING)
    @Column(name = "tier", nullable = false)
    private ProductTier tier = ProductTier.STANDARD;

    @Column(name = "aisle_category", nullable = false, length = 50)
    private String aisleCategory;

    @Column(name = "package_quantity", nullable = false, precision = 10, scale = 2)
    private BigDecimal packageQuantity;

    @Column(name = "package_unit", nullable = false, length = 30)
    private String packageUnit;

    @Column(name = "unit_price", nullable = false, precision = 10, scale = 2)
    private BigDecimal unitPrice;

    @Column(name = "is_available_online", nullable = false)
    private Boolean isAvailableOnline = true;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", insertable = false, updatable = false)
    private LocalDateTime updatedAt;

    @ManyToMany
    @JoinTable(
            name = "product_food_tag",
            joinColumns = @JoinColumn(name = "store_product_id"),
            inverseJoinColumns = @JoinColumn(name = "food_diet_restriction_id")
    )
    private Set<FoodDietRestriction> foodDietRestrictions = new HashSet<>();
}