-- ============================================================================
-- SCHÉMA RELATIONNEL COMPLET - PROJET PRÉPLAT (V1)
-- SGBD : MySQL 8 (Moteur InnoDB pour le support ACID et clés étrangères)
-- Encodage : utf8mb4 (support complet des accents, ligatures 'œ' et symboles)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS preplat_db ; --  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci ;
USE preplat_db;

-- ============================================================================
-- PÔLE 1 : RECETTES, ÉTAPES & MÉDIAS
-- Rôle : Carnet privé de l'utilisateur (user_id) et décomposition des étapes.
-- ============================================================================

CREATE TABLE recipe (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,                            -- Cloisonnement privé par utilisateur
    title VARCHAR(150) NOT NULL,
    description TEXT NULL,
    servings INT NOT NULL DEFAULT 1,                    -- Portions de base de la recette
    prep_time_minutes INT NOT NULL DEFAULT 0,
    cook_time_minutes INT NOT NULL DEFAULT 0,
    main_image_url VARCHAR(255) NULL,                   -- Lien vers image compressée (jamais de BLOB)
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_recipe_user_id (user_id)
) ENGINE=InnoDB;

CREATE TABLE recipe_step (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    recipe_id BIGINT NOT NULL,
    step_order INT NOT NULL,                            -- Ordre d'exécution (1, 2, 3...)
    instruction TEXT NOT NULL,
    duration_minutes INT NOT NULL DEFAULT 1,            -- Durée nominale en minutes
    is_active_task BOOLEAN NOT NULL DEFAULT TRUE,       -- TRUE = manuel/cuisinier, FALSE = cuisson/repos
    target_temperature INT NULL,                        -- Température normalisée en °C (optionnel)
    kitchen_resource_id BIGINT NULL,                    -- Réservé pour V2 (ordonnancement matériel)
    
    CONSTRAINT fk_step_recipe 
        FOREIGN KEY (recipe_id) REFERENCES recipe(id) 
        ON DELETE CASCADE,                              -- Supprime les étapes si la recette est effacée
    CONSTRAINT uq_recipe_step_order 
        UNIQUE (recipe_id, step_order)                  -- Empêche deux étapes n°1 sur la même recette
) ENGINE=InnoDB;

CREATE TABLE recipe_image (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    recipe_id BIGINT NOT NULL,
    image_url VARCHAR(255) NOT NULL,
    image_type VARCHAR(30) NOT NULL DEFAULT 'GALLERY',  -- Ex: 'COVER', 'UTENSIL', 'STEP_HELP'
    caption VARCHAR(255) NULL,
    display_order INT NOT NULL DEFAULT 1,
    
    CONSTRAINT fk_image_recipe 
        FOREIGN KEY (recipe_id) REFERENCES recipe(id) 
        ON DELETE CASCADE
) ENGINE=InnoDB;


-- ============================================================================
-- PÔLE 2 : INGRÉDIENTS & UNITÉS DE CONVERSION
-- Rôle : Référentiel pivot des aliments, macros (OFF) et multiplicateurs physiques.
-- ============================================================================

CREATE TABLE ingredient (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    standard_name VARCHAR(150) NOT NULL,                -- Nom normalisé officiel (ex: 'Farine de blé')
    category VARCHAR(50) NULL,                          -- Verrou de catégorie (ex: 'EPICERIE_SUCREE')
    off_barcode VARCHAR(50) NULL,                       -- Code-barres pour liaison Open Food Facts
    
    -- Valeurs nutritionnelles aux 100g/100ml (DECIMAL strict, zéro FLOAT)
    calories_per_100g DECIMAL(6, 2) NULL DEFAULT 0.00,
    proteins_per_100g DECIMAL(6, 2) NULL DEFAULT 0.00,
    carbs_per_100g DECIMAL(6, 2) NULL DEFAULT 0.00,
    fats_per_100g DECIMAL(6, 2) NULL DEFAULT 0.00,
    
    -- Gestion de la saisie libre (tolérance parser)
    is_custom BOOLEAN NOT NULL DEFAULT FALSE,           -- TRUE si créé à la volée par un utilisateur
    created_by_user_id BIGINT NULL,                     -- Isole l'ingrédient custom à son créateur
    
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_ingredient_name (standard_name),
    INDEX idx_ingredient_barcode (off_barcode)
) ENGINE=InnoDB;

CREATE TABLE unit_conversion (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_unit VARCHAR(30) NOT NULL,                   -- Ex: 'kg', 'gr', 'cl', 'c.a.s', 'lb', 'pint'
    target_unit VARCHAR(30) NOT NULL,                   -- Unité pivot : 'g', 'ml' ou 'piece'
    conversion_factor DECIMAL(10, 4) NOT NULL,          -- Multiplicateur (ex: 1000.0000 pour kg -> g)
    system_origin VARCHAR(10) NOT NULL DEFAULT 'METRIC',-- 'METRIC', 'US', 'UK' (pour pintes/volumes)
    
    CONSTRAINT uq_source_system 
        UNIQUE (source_unit, system_origin)
) ENGINE=InnoDB;

CREATE TABLE recipe_ingredient (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    recipe_id BIGINT NOT NULL,
    ingredient_id BIGINT NOT NULL,
    quantity DECIMAL(10, 2) NULL,                       -- Nullable pour quantités floues ('1 pincée')
    unit VARCHAR(30) NULL,                              -- Ex: 'g', 'ml', 'piece', 'pinchee'
    
    CONSTRAINT fk_ri_recipe 
        FOREIGN KEY (recipe_id) REFERENCES recipe(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_ri_ingredient 
        FOREIGN KEY (ingredient_id) REFERENCES ingredient(id) 
        ON DELETE RESTRICT,                             -- Interdit de supprimer un ingrédient utilisé
    CONSTRAINT uq_recipe_ingredient_unit 
        UNIQUE (recipe_id, ingredient_id, unit)
) ENGINE=InnoDB;


-- ============================================================================
-- PÔLE 3 : PLACARD & INVENTAIRE DU DOMICILE (V1 SIMPLIFIÉE)
-- Rôle : Mémorise ce que l'utilisateur possède déjà pour le décocher des courses.
-- ============================================================================

CREATE TABLE pantry_item (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    ingredient_id BIGINT NOT NULL,
    is_in_stock BOOLEAN NOT NULL DEFAULT TRUE,          -- Indicateur binaire simple pour la V1
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_pantry_ingredient 
        FOREIGN KEY (ingredient_id) REFERENCES ingredient(id) 
        ON DELETE RESTRICT,
    CONSTRAINT uq_user_ingredient 
        UNIQUE (user_id, ingredient_id)
) ENGINE=InnoDB;


-- ============================================================================
-- PÔLE 4 : MAGASINS, CATALOGUE RAYON & RESTRICTIONS ALIMENTAIRES
-- Rôle : Enseignes belges, formats de vente, prix, gammes et régimes/allergènes.
-- ============================================================================

CREATE TABLE food_diet_restriction (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,                   -- Ex: 'GLUTEN', 'LACTOSE', 'NUTS', 'VEGAN'
    label_fr VARCHAR(100) NOT NULL,                     -- Ex: 'Contient du gluten', 'Compatible Vegan'
    tag_type ENUM('ALLERGEN', 'DIET') NOT NULL          -- ALLERGEN = ce qu'il contient / DIET = ce qu'il est
) ENGINE=InnoDB;

CREATE TABLE ingredient_food_tag (
    ingredient_id BIGINT NOT NULL,
    food_diet_restriction_id BIGINT NOT NULL,
    PRIMARY KEY (ingredient_id, food_diet_restriction_id),
    
    CONSTRAINT fk_ift_ingredient 
        FOREIGN KEY (ingredient_id) REFERENCES ingredient(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_ift_restriction 
        FOREIGN KEY (food_diet_restriction_id) REFERENCES food_diet_restriction(id) 
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE store (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,                  -- 'Colruyt', 'Delhaize', 'Albert Heijn', 'Carrefour'
    region_coverage VARCHAR(50) NOT NULL,               -- 'NATIONAL', 'FLANDRE', 'WALLONIE_BXL'
    website_url VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE store_product (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    store_id BIGINT NOT NULL,
    ingredient_id BIGINT NOT NULL,                      -- Lien pivot anti-ambiguïté (évite faux positifs)
    
    product_name VARCHAR(200) NOT NULL,                 -- Ex: 'Farine de blé Everyday 1 kg'
    brand VARCHAR(100) NULL,                            -- Ex: 'Everyday', 'Boni', 'Delhaize Bio'
    tier ENUM('BUDGET', 'STANDARD', 'PREMIUM') NOT NULL DEFAULT 'STANDARD',
    aisle_category VARCHAR(50) NOT NULL,                -- Verrou de rayon (ex: 'EPICERIE_SUCREE')
    
    -- Données pour le calcul de conditionnement (arrondi supérieur / Knapsack)
    package_quantity DECIMAL(10, 2) NOT NULL,           -- Ex: 1000.00 (pour 1 kg) ou 6.00 (boîte œufs)
    package_unit VARCHAR(30) NOT NULL,                  -- Ex: 'g', 'ml', 'piece'
    unit_price DECIMAL(10, 2) NOT NULL,                 -- Prix en euros (DECIMAL exact)
    
    is_available_online BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_sp_store 
        FOREIGN KEY (store_id) REFERENCES store(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_sp_ingredient 
        FOREIGN KEY (ingredient_id) REFERENCES ingredient(id) 
        ON DELETE RESTRICT,
    INDEX idx_store_ingredient_tier (store_id, ingredient_id, tier)
) ENGINE=InnoDB;

CREATE TABLE product_food_tag (
    store_product_id BIGINT NOT NULL,
    food_diet_restriction_id BIGINT NOT NULL,
    PRIMARY KEY (store_product_id, food_diet_restriction_id),
    
    CONSTRAINT fk_pft_product 
        FOREIGN KEY (store_product_id) REFERENCES store_product(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_pft_restriction 
        FOREIGN KEY (food_diet_restriction_id) REFERENCES food_diet_restriction(id) 
        ON DELETE CASCADE
) ENGINE=InnoDB;


-- ============================================================================
-- PÔLE 5 : PLANIFICATION DES REPAS & SESSIONS DE COURSES
-- Rôle : Regroupement de recettes pour une session et ajustement des portions.
-- ============================================================================

CREATE TABLE meal_plan (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    title VARCHAR(150) NOT NULL DEFAULT 'Ma session de préparation',
    planned_date DATE NULL,
    selected_store_id BIGINT NULL,                      -- Règle V1 : 1 session de courses = 1 magasin
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_mp_store 
        FOREIGN KEY (selected_store_id) REFERENCES store(id) 
        ON DELETE SET NULL,
    INDEX idx_meal_plan_user (user_id)
) ENGINE=InnoDB;

CREATE TABLE meal_plan_recipe (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    meal_plan_id BIGINT NOT NULL,
    recipe_id BIGINT NOT NULL,
    target_servings INT NOT NULL,                       -- Permet d'adapter les quantités (ex: 6 parts)
    
    CONSTRAINT fk_mpr_meal_plan 
        FOREIGN KEY (meal_plan_id) REFERENCES meal_plan(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_mpr_recipe 
        FOREIGN KEY (recipe_id) REFERENCES recipe(id) 
        ON DELETE CASCADE,
    CONSTRAINT uq_plan_recipe 
        UNIQUE (meal_plan_id, recipe_id)
) ENGINE=InnoDB;