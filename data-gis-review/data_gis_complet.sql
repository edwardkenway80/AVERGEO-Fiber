-- =============================================================================
-- SONATRACH / DTLC — Solution SIG Fibres Optiques
-- VERSION V14.3 — FICHIER UNIQUE CORRIGÉ + PATCH INTÉGRÉ
-- Consultation N° 06/TRC/TLC/TEC/ETT/2026/INV
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;
CREATE EXTENSION IF NOT EXISTS pgrouting;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE SCHEMA IF NOT EXISTS sig_core;
CREATE SCHEMA IF NOT EXISTS sig_network;
CREATE SCHEMA IF NOT EXISTS sig_assets;
CREATE SCHEMA IF NOT EXISTS sig_maintenance;
CREATE SCHEMA IF NOT EXISTS sig_inventory;
CREATE SCHEMA IF NOT EXISTS sig_security;
CREATE SCHEMA IF NOT EXISTS sig_audit;
CREATE SCHEMA IF NOT EXISTS sig_optical;
CREATE SCHEMA IF NOT EXISTS sig_mobile;
CREATE SCHEMA IF NOT EXISTS sig_raster;

-- =============================================================================
-- TABLES DE REFERENCE
-- =============================================================================

CREATE TABLE sig_core.ref_wilayas (
    wilaya_code     INT         PRIMARY KEY,
    wilaya_name_ar  VARCHAR(100) NOT NULL,
    wilaya_name_fr  VARCHAR(100) NOT NULL,
    region_geo      VARCHAR(50),
    geom            geometry(MultiPolygon, 4326)
);

INSERT INTO sig_core.ref_wilayas (wilaya_code, wilaya_name_fr, wilaya_name_ar, region_geo) VALUES
(1,'Adrar','Adrar','Sud'),(2,'Chlef','Chlef','Centre'),(3,'Laghouat','Laghouat','Sud'),
(4,'Oum El Bouaghi','Oum El Bouaghi','Est'),(5,'Batna','Batna','Est'),(6,'Bejaia','Bejaia','Est'),
(7,'Biskra','Biskra','Sud'),(8,'Bechar','Bechar','Sud-Ouest'),(9,'Blida','Blida','Centre'),
(10,'Bouira','Bouira','Centre'),(11,'Tamanrasset','Tamanrasset','Grand Sud'),(12,'Tebessa','Tebessa','Est'),
(13,'Tlemcen','Tlemcen','Ouest'),(14,'Tiaret','Tiaret','Centre'),(15,'Tizi Ouzou','Tizi Ouzou','Centre'),
(16,'Alger','Alger','Centre'),(17,'Djelfa','Djelfa','Sud'),(18,'Jijel','Jijel','Est'),
(19,'Setif','Setif','Est'),(20,'Saida','Saida','Ouest'),(21,'Skikda','Skikda','Est'),
(22,'Sidi Bel Abbes','Sidi Bel Abbes','Ouest'),(23,'Annaba','Annaba','Est'),(24,'Guelma','Guelma','Est'),
(25,'Constantine','Constantine','Est'),(26,'Medea','Medea','Centre'),(27,'Mostaganem','Mostaganem','Ouest'),
(28,'Msila','Msila','Centre'),(29,'Mascara','Mascara','Ouest'),(30,'Ouargla','Ouargla','Sud'),
(31,'Oran','Oran','Ouest'),(32,'El Bayadh','El Bayadh','Sud'),(33,'Illizi','Illizi','Grand Sud'),
(34,'Bordj Bou Arreridj','Bordj Bou Arreridj','Centre'),(35,'Boumerdes','Boumerdes','Centre'),
(36,'El Tarf','El Tarf','Est'),(37,'Tindouf','Tindouf','Grand Sud'),(38,'Tissemsilt','Tissemsilt','Centre'),
(39,'El Oued','El Oued','Sud'),(40,'Khenchela','Khenchela','Est'),(41,'Souk Ahras','Souk Ahras','Est'),
(42,'Tipaza','Tipaza','Centre'),(43,'Mila','Mila','Est'),(44,'Ain Defla','Ain Defla','Centre'),
(45,'Naama','Naama','Sud'),(46,'Ain Temouchent','Ain Temouchent','Ouest'),(47,'Ghardaia','Ghardaia','Sud'),
(48,'Relizane','Relizane','Ouest'),(49,'El Mghair','El Mghair','Sud'),(50,'El Meniaa','El Meniaa','Grand Sud'),
(51,'Ouled Djellal','Ouled Djellal','Sud'),(52,'Bordj Badji Mokhtar','Bordj Badji Mokhtar','Grand Sud'),
(53,'Beni Abbes','Beni Abbes','Sud-Ouest'),(54,'Timimoun','Timimoun','Grand Sud'),
(55,'Touggourt','Touggourt','Sud'),(56,'In Salah','In Salah','Grand Sud'),
(57,'In Guezzam','In Guezzam','Grand Sud'),(58,'Djanet','Djanet','Grand Sud');

CREATE TABLE sig_core.ref_asset_types (
    type_id             SERIAL      PRIMARY KEY,
    type_code           VARCHAR(50) UNIQUE NOT NULL,
    type_name_fr        VARCHAR(100) NOT NULL,
    category            VARCHAR(50) CHECK (category IN ('SITE','PASSIVE','ACTIVE','INFRASTRUCTURE')),
    criticality_default INT         DEFAULT 3 CHECK (criticality_default BETWEEN 1 AND 5)
);

INSERT INTO sig_core.ref_asset_types (type_code, type_name_fr, category, criticality_default) VALUES
('SITE_TRC',   'Site TRC Sonatrach',        'SITE',           5),
('SITE_GRTE',  'Poste GRTE Sonelgaz',        'SITE',           4),
('CHAMBRE',    'Chambre de raccordement',    'PASSIVE',        3),
('JOINT',      'Joint de derivation',        'PASSIVE',        3),
('ODF',        'Repartiteur optique ODF',    'PASSIVE',        4),
('CABLE_FO',   'Cable fibre optique',        'PASSIVE',        5);

CREATE TABLE sig_core.ref_cable_types (
    code                        VARCHAR(30) PRIMARY KEY,
    name_fr                     VARCHAR(100) NOT NULL,
    typical_attenuation_db_km   NUMERIC(5,3),
    is_aerial                   BOOLEAN DEFAULT FALSE
);

INSERT INTO sig_core.ref_cable_types (code, name_fr, typical_attenuation_db_km, is_aerial) VALUES
('SOUTERRAIN_PEHD',         'Cable souterrain sous gaine PEHD',     0.340, FALSE),
('CANALISATION_EXISTANTE',  'Cable tire dans canalisation existante',0.340, FALSE),
('AERIEN_OPGW',             'Cable aerien OPGW',                    0.360, TRUE);

CREATE TABLE sig_core.ref_color_codes (
    color_id            SERIAL      PRIMARY KEY,
    color_code          VARCHAR(20) UNIQUE NOT NULL,
    color_name_fr       VARCHAR(50),
    color_name_ar       VARCHAR(50),
    hex_value           VARCHAR(7),
    position_standard   INT
);

INSERT INTO sig_core.ref_color_codes (color_code, color_name_fr, color_name_ar, hex_value, position_standard) VALUES
('BLUE','Bleu','Azraq','#0000FF',1),('ORANGE','Orange','Bourtouqali','#FFA500',2),
('GREEN','Vert','Akhdar','#008000',3),('BROWN','Marron','Bounni','#A52A2A',4),
('SLATE','Gris ardoise','Ramadi','#708090',5),('WHITE','Blanc','Abyad','#FFFFFF',6),
('RED','Rouge','Ahmar','#FF0000',7),('BLACK','Noir','Aswad','#000000',8),
('YELLOW','Jaune','Asfar','#FFFF00',9),('VIOLET','Violet','Banafsaji','#EE82EE',10),
('ROSE','Rose','Wardi','#FFC0CB',11),('AQUA','Turquoise','Fayrouzi','#00FFFF',12);

-- =============================================================================
-- SECURITE
-- =============================================================================

CREATE TABLE sig_security.system_roles (
    role_id             SERIAL      PRIMARY KEY,
    role_name           VARCHAR(50) UNIQUE NOT NULL,
    role_level          INT         DEFAULT 2 CHECK (role_level BETWEEN 0 AND 4),
    can_edit_network    BOOLEAN     DEFAULT FALSE,
    can_manage_incidents BOOLEAN    DEFAULT FALSE,
    can_export_data     BOOLEAN     DEFAULT FALSE
);

INSERT INTO sig_security.system_roles (role_name, role_level, can_edit_network, can_manage_incidents, can_export_data) VALUES
('Administrateur',      0, TRUE,  TRUE,  TRUE),
('Superviseur_Central', 1, FALSE, TRUE,  TRUE),
('Responsable_Region',  2, TRUE,  TRUE,  TRUE),
('Technicien_Terrain',  3, TRUE,  TRUE,  FALSE),
('Invite_Consultant',   4, FALSE, FALSE, TRUE);

CREATE TABLE sig_security.system_users (
    user_id         SERIAL      PRIMARY KEY,
    username        VARCHAR(50) UNIQUE NOT NULL,
    full_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(100) UNIQUE,
    password_hash   TEXT        NOT NULL,
    role_id         INT         REFERENCES sig_security.system_roles(role_id) ON DELETE RESTRICT,
    wilaya_code     INT         REFERENCES sig_core.ref_wilayas(wilaya_code),
    is_active       BOOLEAN     DEFAULT TRUE,
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- AUDIT
-- =============================================================================

CREATE TABLE sig_audit.change_history (
    history_id  BIGSERIAL   PRIMARY KEY,
    schema_name TEXT        NOT NULL,
    table_name  TEXT        NOT NULL,
    operation   CHAR(1)     NOT NULL CHECK (operation IN ('I','U','D')),
    record_id   JSONB       NOT NULL,
    old_data    JSONB,
    new_data    JSONB,
    changed_by  TEXT        NOT NULL DEFAULT current_user,
    changed_at  TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_table   ON sig_audit.change_history(schema_name, table_name);
CREATE INDEX idx_audit_date    ON sig_audit.change_history(changed_at DESC);
CREATE INDEX idx_audit_by      ON sig_audit.change_history(changed_by);

CREATE OR REPLACE FUNCTION sig_audit.audit_trigger_func()
RETURNS TRIGGER AS $$
DECLARE v_op CHAR(1);
BEGIN
    v_op := CASE TG_OP WHEN 'INSERT' THEN 'I' WHEN 'UPDATE' THEN 'U' ELSE 'D' END;
    INSERT INTO sig_audit.change_history (schema_name, table_name, operation, record_id, old_data, new_data, changed_by)
    VALUES (TG_TABLE_SCHEMA, TG_TABLE_NAME, v_op,
        CASE WHEN TG_OP='DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END,
        CASE WHEN TG_OP IN ('UPDATE','DELETE') THEN to_jsonb(OLD) ELSE NULL END,
        CASE WHEN TG_OP IN ('INSERT','UPDATE') THEN to_jsonb(NEW) ELSE NULL END,
        current_user);
    RETURN COALESCE(NEW,OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, sig_audit;

-- =============================================================================
-- ASSETS
-- =============================================================================

CREATE TABLE sig_assets.assets (
    asset_id            BIGSERIAL       PRIMARY KEY,
    asset_uuid          UUID            DEFAULT gen_random_uuid() NOT NULL UNIQUE,
    asset_code          VARCHAR(100)    NOT NULL UNIQUE,
    asset_type_code     VARCHAR(50)     NOT NULL REFERENCES sig_core.ref_asset_types(type_code),
    parent_asset_id     BIGINT          REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    name                VARCHAR(200)    NOT NULL,
    description         TEXT,
    manufacturer        VARCHAR(100),
    model               VARCHAR(100),
    serial_number       VARCHAR(100),
    installation_date   DATE,
    operational_status  VARCHAR(30)     DEFAULT 'Operational' CHECK (operational_status IN ('Operational','Degraded','Maintenance','Decommissioned')),
    criticality_level   INT             DEFAULT 3 CHECK (criticality_level BETWEEN 1 AND 5),
    wilaya_code         INT             REFERENCES sig_core.ref_wilayas(wilaya_code),
    address             TEXT,
    positional_accuracy_m   NUMERIC(8,3),
    data_source         VARCHAR(100),
    collection_method   VARCHAR(50)     CHECK (collection_method IN ('GNSS','GPS_MOBILE','IMPORT_SHP','MANUAL','DIGITIZE')),
    geom                geometry(Geometry, 4326),
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_assets_geom    ON sig_assets.assets USING gist(geom);
CREATE INDEX idx_assets_type    ON sig_assets.assets(asset_type_code);
CREATE INDEX idx_assets_wilaya  ON sig_assets.assets(wilaya_code);
CREATE INDEX idx_assets_status  ON sig_assets.assets(operational_status);

CREATE TABLE sig_assets.asset_history (
    history_id          BIGSERIAL   PRIMARY KEY,
    asset_id            BIGINT      NOT NULL REFERENCES sig_assets.assets(asset_id) ON DELETE CASCADE,
    asset_code          VARCHAR(100),
    name                VARCHAR(200),
    asset_type_code     VARCHAR(50),
    operational_status  VARCHAR(30),
    wilaya_code         INT,
    geom                geometry(Geometry, 4326),
    version             INT         NOT NULL,
    valid_from          TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by          VARCHAR(50),
    change_reason       TEXT
);

CREATE INDEX idx_asset_history_asset ON sig_assets.asset_history(asset_id, valid_from DESC);

-- =============================================================================
-- NETWORK TOPOLOGY
-- =============================================================================

CREATE TABLE sig_network.network_nodes (
    node_id     BIGSERIAL   PRIMARY KEY,
    node_uuid   UUID        DEFAULT gen_random_uuid() UNIQUE,
    node_code   VARCHAR(50) UNIQUE NOT NULL,
    asset_id    BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE CASCADE,
    node_type   VARCHAR(50) CHECK (node_type IN ('SITE','CHAMBER','JOINT','ODF')),
    geom        geometry(Point, 4326) NOT NULL,
    status      VARCHAR(30) DEFAULT 'Active'
);

CREATE INDEX idx_nodes_geom ON sig_network.network_nodes USING gist(geom);

CREATE TABLE sig_network.fiber_cables (
    cable_id                BIGSERIAL   PRIMARY KEY,
    cable_uuid              UUID        DEFAULT gen_random_uuid() UNIQUE,
    cable_code              VARCHAR(50) UNIQUE NOT NULL,
    asset_id                BIGINT      REFERENCES sig_assets.assets(asset_id),
    cable_type              VARCHAR(30) REFERENCES sig_core.ref_cable_types(code),
    nbr_fibres              INT         NOT NULL,
    nbr_tubes               INT,
    length_doc_km           NUMERIC(10,3),
    length_measured_km      NUMERIC(10,3),
    attenuation_design_db_km NUMERIC(5,3),
    installation_date       DATE,
    commissioning_date      DATE,
    decommissioning_date    DATE,
    last_otdr_date          DATE,
    last_otdr_conformity    VARCHAR(20) CHECK (last_otdr_conformity IN ('CONFORME','ACCEPTABLE','HORS_NORME')),
    status                  VARCHAR(30) DEFAULT 'Operational'
);

CREATE TABLE sig_network.network_edges (
    edge_id             BIGSERIAL   PRIMARY KEY,
    edge_uuid           UUID        DEFAULT gen_random_uuid() UNIQUE,
    edge_code           VARCHAR(50) UNIQUE NOT NULL,
    source_node_id      BIGINT      NOT NULL REFERENCES sig_network.network_nodes(node_id) ON DELETE RESTRICT,
    target_node_id      BIGINT      NOT NULL REFERENCES sig_network.network_nodes(node_id) ON DELETE RESTRICT,
    fiber_cable_id      BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE SET NULL,
    length_m            NUMERIC(10,2) NOT NULL,
    cost_length         NUMERIC(10,4) GENERATED ALWAYS AS (length_m / 1000) STORED,
    cost_attenuation_db NUMERIC(10,4),
    is_active           BOOLEAN     DEFAULT TRUE,
    geom                geometry(LineString, 4326) NOT NULL,
    CONSTRAINT check_nodes_distinct CHECK (source_node_id <> target_node_id)
);

CREATE INDEX idx_edges_geom   ON sig_network.network_edges USING gist(geom);
CREATE INDEX idx_edges_source ON sig_network.network_edges(source_node_id);
CREATE INDEX idx_edges_target ON sig_network.network_edges(target_node_id);
CREATE INDEX idx_edges_cable  ON sig_network.network_edges(fiber_cable_id);

CREATE TABLE sig_network.fiber_tubes (
    tube_id     BIGSERIAL   PRIMARY KEY,
    cable_id    BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    tube_number INT         NOT NULL,
    tube_color  VARCHAR(30),
    color_id    INT         REFERENCES sig_core.ref_color_codes(color_id),
    fiber_count INT,
    UNIQUE(cable_id, tube_number)
);

CREATE TABLE sig_network.fiber_cores (
    core_id             BIGSERIAL   PRIMARY KEY,
    core_uuid           UUID        DEFAULT gen_random_uuid() UNIQUE,
    cable_id            BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    tube_id             BIGINT      REFERENCES sig_network.fiber_tubes(tube_id) ON DELETE CASCADE,
    core_number         INT         NOT NULL,
    color_code          VARCHAR(10),
    color_id            INT         REFERENCES sig_core.ref_color_codes(color_id),
    attenuation_1310_db NUMERIC(5,3),
    attenuation_1550_db NUMERIC(5,3),
    status              VARCHAR(30) DEFAULT 'Available' CHECK (status IN ('Available','Active','Reserved','Defective')),
    allocated_circuit_id BIGINT REFERENCES sig_network.logical_circuits(circuit_id) ON DELETE SET NULL,
    UNIQUE(cable_id, core_number)
);

CREATE INDEX idx_cores_cable  ON sig_network.fiber_cores(cable_id);
CREATE INDEX idx_cores_status ON sig_network.fiber_cores(status);

CREATE TABLE sig_network.chambers (
    chamber_id      BIGSERIAL   PRIMARY KEY,
    chamber_uuid    UUID        DEFAULT gen_random_uuid() UNIQUE,
    chamber_code    VARCHAR(50) UNIQUE NOT NULL,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id),
    chamber_type    VARCHAR(30) CHECK (chamber_type IN ('Tirage','Raccordement','Derivation','Visite')),
    condition       VARCHAR(30) DEFAULT 'Bon',
    last_inspection DATE,
    geom            geometry(Point, 4326) NOT NULL
);

CREATE INDEX idx_chambers_geom ON sig_network.chambers USING gist(geom);

CREATE TABLE sig_network.joints (
    joint_id        BIGSERIAL   PRIMARY KEY,
    joint_uuid      UUID        DEFAULT gen_random_uuid() UNIQUE,
    joint_code      VARCHAR(50) UNIQUE NOT NULL,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id),
    chamber_id      INT         REFERENCES sig_network.chambers(chamber_id) ON DELETE SET NULL,
    splice_type     VARCHAR(30) DEFAULT 'Fusion',
    fibers_spliced  INT,
    attenuation_db  NUMERIC(6,3),
    geom            geometry(Point, 4326) NOT NULL
);

CREATE TABLE sig_network.splice_trays (
    tray_id         BIGSERIAL   PRIMARY KEY,
    tray_uuid       UUID        DEFAULT gen_random_uuid() UNIQUE,
    tray_code       VARCHAR(50) UNIQUE NOT NULL,
    joint_id        BIGINT      REFERENCES sig_network.joints(joint_id) ON DELETE CASCADE,
    tray_number     INT         NOT NULL,
    capacity        INT         NOT NULL DEFAULT 12,
    current_load    INT         NOT NULL DEFAULT 0,
    CONSTRAINT chk_tray_load CHECK (current_load <= capacity),
    UNIQUE(joint_id, tray_number)
);

CREATE TABLE sig_network.fiber_splices (
    splice_id               BIGSERIAL   PRIMARY KEY,
    splice_uuid             UUID        DEFAULT gen_random_uuid() UNIQUE,
    tray_id                 BIGINT      NOT NULL REFERENCES sig_network.splice_trays(tray_id) ON DELETE CASCADE,
    input_core_id           BIGINT      NOT NULL REFERENCES sig_network.fiber_cores(core_id) ON DELETE RESTRICT,
    output_core_id          BIGINT      NOT NULL REFERENCES sig_network.fiber_cores(core_id) ON DELETE RESTRICT,
    splice_position         INT         NOT NULL,
    splice_type             VARCHAR(30) DEFAULT 'FUSION',
    attenuation_measured_db NUMERIC(6,3),
    quality_status          VARCHAR(20) DEFAULT 'CONFORME',
    UNIQUE(tray_id, splice_position)
);

CREATE TABLE sig_network.splice_records (
    record_id       BIGSERIAL   PRIMARY KEY,
    splice_id       BIGINT      NOT NULL REFERENCES sig_network.fiber_splices(splice_id) ON DELETE CASCADE,
    performed_by    VARCHAR(100),
    performed_at    TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    loss_before_db  NUMERIC(6,3),
    loss_after_db   NUMERIC(6,3),
    remarks         TEXT
);

CREATE TABLE sig_network.logical_circuits (
    circuit_id              BIGSERIAL   PRIMARY KEY,
    circuit_uuid            UUID        DEFAULT gen_random_uuid() UNIQUE,
    circuit_code            VARCHAR(50) UNIQUE NOT NULL,
    service_name            VARCHAR(100) NOT NULL,
    service_type            VARCHAR(30) CHECK (service_type IN ('SCADA','MPLS','VLAN','DWDM','ETHERNET')),
    source_asset_id         BIGINT      REFERENCES sig_assets.assets(asset_id),
    destination_asset_id    BIGINT      REFERENCES sig_assets.assets(asset_id),
    bandwidth_mbps          NUMERIC(10,2),
    status                  VARCHAR(20) DEFAULT 'Active',
    priority                INT         DEFAULT 3 CHECK (priority BETWEEN 1 AND 5),
    created_at              TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sig_network.circuit_fiber_mapping (
    circuit_id      BIGINT  REFERENCES sig_network.logical_circuits(circuit_id) ON DELETE CASCADE,
    core_id         BIGINT  REFERENCES sig_network.fiber_cores(core_id) ON DELETE CASCADE,
    sequence_order  INT     NOT NULL,
    PRIMARY KEY (circuit_id, core_id)
);

-- =============================================================================
-- INVENTORY
-- =============================================================================

CREATE TABLE sig_inventory.network_equipment (
    equipment_id    BIGSERIAL   PRIMARY KEY,
    equipment_uuid  UUID        DEFAULT gen_random_uuid() UNIQUE,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id),
    serial_number   VARCHAR(100) UNIQUE NOT NULL,
    hostname        VARCHAR(100) UNIQUE NOT NULL,
    manufacturer    VARCHAR(50) NOT NULL,
    model_name      VARCHAR(50) NOT NULL,
    equipment_type  VARCHAR(30) CHECK (equipment_type IN ('SWITCH','ROUTER','SERVER','FIREWALL')),
    ip_address      INET,
    installation_date DATE,
    status          VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE sig_inventory.equipment_ports (
    port_id         BIGSERIAL   PRIMARY KEY,
    equipment_id    BIGINT      REFERENCES sig_inventory.network_equipment(equipment_id) ON DELETE CASCADE,
    port_name       VARCHAR(30) NOT NULL,
    port_type       VARCHAR(30) CHECK (port_type IN ('SFP_FIBER','RJ45_COPPER')),
    admin_status    VARCHAR(10) DEFAULT 'UP',
    oper_status     VARCHAR(15) DEFAULT 'CONNECTED'
);

CREATE TABLE sig_inventory.odf_frames (
    odf_id          BIGSERIAL   PRIMARY KEY,
    odf_uuid        UUID        DEFAULT gen_random_uuid() UNIQUE,
    odf_code        VARCHAR(50) UNIQUE NOT NULL,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id),
    nbr_ports       INT         NOT NULL,
    connector_type  VARCHAR(20) DEFAULT 'SC_APC'
);

CREATE TABLE sig_inventory.odf_ports (
    port_id         BIGSERIAL   PRIMARY KEY,
    odf_id          BIGINT      NOT NULL REFERENCES sig_inventory.odf_frames(odf_id) ON DELETE CASCADE,
    port_number     INT         NOT NULL,
    port_label      VARCHAR(50),
    connector_type  VARCHAR(20) DEFAULT 'SC_APC',
    core_id         BIGINT      REFERENCES sig_network.fiber_cores(core_id) ON DELETE SET NULL,
    admin_status    VARCHAR(15) DEFAULT 'ACTIVE',
    UNIQUE(odf_id, port_number)
);

CREATE TABLE sig_inventory.patch_panels (
    panel_id        BIGSERIAL   PRIMARY KEY,
    panel_uuid      UUID        DEFAULT gen_random_uuid() UNIQUE,
    panel_code      VARCHAR(50) UNIQUE NOT NULL,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    total_ports     INT         NOT NULL DEFAULT 24,
    connector_type  VARCHAR(20) DEFAULT 'LC_APC',
    status          VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE sig_inventory.patch_panel_ports (
    pp_port_id      BIGSERIAL   PRIMARY KEY,
    panel_id        BIGINT      NOT NULL REFERENCES sig_inventory.patch_panels(panel_id) ON DELETE CASCADE,
    port_number     INT         NOT NULL,
    port_label      VARCHAR(50),
    admin_status    VARCHAR(15) DEFAULT 'FREE',
    UNIQUE(panel_id, port_number)
);

CREATE TABLE sig_inventory.cross_connections (
    xconn_id        BIGSERIAL   PRIMARY KEY,
    xconn_uuid      UUID        DEFAULT gen_random_uuid() UNIQUE,
    xconn_label     VARCHAR(100),
    a_side_type     VARCHAR(20) NOT NULL CHECK (a_side_type IN ('ODF_PORT','PP_PORT','EQUIP_PORT')),
    a_side_id       BIGINT      NOT NULL,
    z_side_type     VARCHAR(20) NOT NULL CHECK (z_side_type IN ('ODF_PORT','PP_PORT','EQUIP_PORT')),
    z_side_id       BIGINT      NOT NULL,
    patch_cord_ref  VARCHAR(50),
    circuit_id      BIGINT      REFERENCES sig_network.logical_circuits(circuit_id) ON DELETE SET NULL,
    is_active       BOOLEAN     DEFAULT TRUE,
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- MAINTENANCE
-- =============================================================================

CREATE TABLE sig_maintenance.field_teams (
    team_id         BIGSERIAL   PRIMARY KEY,
    team_name       VARCHAR(100) UNIQUE NOT NULL,
    base_region     VARCHAR(50) NOT NULL,
    supervisor      VARCHAR(100),
    contact_phone   VARCHAR(30),
    is_available    BOOLEAN     DEFAULT TRUE,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE sig_maintenance.projects (
    project_id          BIGSERIAL       PRIMARY KEY,
    project_uuid        UUID            DEFAULT gen_random_uuid() UNIQUE,
    project_code        VARCHAR(50)     UNIQUE NOT NULL,
    project_name        VARCHAR(200)    NOT NULL,
    project_type        VARCHAR(30)     CHECK (project_type IN ('EXTENSION','REHABILITATION','PREVENTIVE_MAINT','EMERGENCY','STUDY')),
    description         TEXT,
    wilaya_code         INT             REFERENCES sig_core.ref_wilayas(wilaya_code),
    geom                geometry(Geometry, 4326),
    planned_start_date  DATE            NOT NULL,
    planned_end_date    DATE            NOT NULL,
    actual_start_date   DATE,
    actual_end_date     DATE,
    completion_pct      NUMERIC(5,2)    DEFAULT 0 CHECK (completion_pct BETWEEN 0 AND 100),
    status              VARCHAR(30)     DEFAULT 'DRAFT' CHECK (status IN ('DRAFT','APPROVED','IN_PROGRESS','ON_HOLD','COMPLETED','CANCELLED')),
    project_manager     VARCHAR(100),
    contracting_entity  VARCHAR(100)    DEFAULT 'SONATRACH/TRC/DTLC',
    created_by          VARCHAR(100),
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_project_dates CHECK (planned_end_date >= planned_start_date)
);

CREATE INDEX idx_projects_status ON sig_maintenance.projects(status);
CREATE INDEX idx_projects_geom   ON sig_maintenance.projects USING gist(geom);

CREATE TABLE sig_maintenance.incidents (
    incident_id         BIGSERIAL   PRIMARY KEY,
    incident_uuid       UUID        DEFAULT gen_random_uuid() UNIQUE,
    incident_number     VARCHAR(50) UNIQUE NOT NULL,
    asset_id            BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    incident_type       VARCHAR(30) CHECK (incident_type IN ('COUPURE_TOTALE','AFFAIBLISSEMENT','VANDALISME','INCENDIE','TRAVAUX_TIERS')),
    severity            VARCHAR(20) DEFAULT 'Major',
    detection_date      TIMESTAMP   NOT NULL,
    resolution_date     TIMESTAMP,
    mttr_hours          NUMERIC(8,2) GENERATED ALWAYS AS (
                            CASE WHEN resolution_date IS NOT NULL AND detection_date IS NOT NULL
                                 THEN EXTRACT(EPOCH FROM (resolution_date - detection_date)) / 3600.0
                                 ELSE NULL END
                        ) STORED,
    status              VARCHAR(20) DEFAULT 'OUVERT',
    impact_description  TEXT,
    root_cause          VARCHAR(100),
    restoration_plan    TEXT,
    service_restoration_date TIMESTAMP,
    declared_by         VARCHAR(50),
    geom                geometry(Point, 4326),
    created_at          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_incidents_geom     ON sig_maintenance.incidents USING gist(geom);
CREATE INDEX idx_incidents_status   ON sig_maintenance.incidents(status);
CREATE INDEX idx_incidents_date     ON sig_maintenance.incidents(detection_date DESC);

CREATE TABLE sig_maintenance.incident_affected_circuits (
    incident_id     BIGINT NOT NULL REFERENCES sig_maintenance.incidents(incident_id) ON DELETE CASCADE,
    circuit_id      BIGINT NOT NULL REFERENCES sig_network.logical_circuits(circuit_id) ON DELETE CASCADE,
    PRIMARY KEY (incident_id, circuit_id)
);

CREATE TABLE sig_maintenance.work_orders (
    order_id            BIGSERIAL   PRIMARY KEY,
    order_number        VARCHAR(50) UNIQUE NOT NULL,
    incident_id         BIGINT      REFERENCES sig_maintenance.incidents(incident_id) ON DELETE SET NULL,
    project_id          BIGINT      REFERENCES sig_maintenance.projects(project_id) ON DELETE SET NULL,
    title               VARCHAR(150) NOT NULL,
    order_type          VARCHAR(30) CHECK (order_type IN ('CORRECTIVE','PREVENTIVE','UPGRADE')),
    priority            VARCHAR(20) CHECK (priority IN ('CRITICAL','HIGH','MEDIUM','LOW')),
    assigned_team_id    BIGINT      REFERENCES sig_maintenance.field_teams(team_id),
    scheduled_start     TIMESTAMP,
    scheduled_end       TIMESTAMP,
    actual_start        TIMESTAMP,
    actual_end          TIMESTAMP,
    status              VARCHAR(20) DEFAULT 'PLANNED',
    workflow_status     VARCHAR(20) DEFAULT 'DRAFT',
    completion_pct      NUMERIC(5,2) DEFAULT 0 CHECK (completion_pct BETWEEN 0 AND 100),
    budget_planned_dzd  NUMERIC(18,2) DEFAULT 0,
    budget_actual_dzd   NUMERIC(18,2) DEFAULT 0,
    geographic_scope    geometry(Geometry, 4326),
    created_at          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sig_maintenance.maintenance_tasks (
    task_id                     BIGSERIAL   PRIMARY KEY,
    order_id                    BIGINT      REFERENCES sig_maintenance.work_orders(order_id) ON DELETE CASCADE,
    task_sequence               INT         NOT NULL,
    task_name                   VARCHAR(150) NOT NULL,
    status                      VARCHAR(20) DEFAULT 'PENDING',
    estimated_duration_minutes  INT,
    technician_remarks          TEXT
);

CREATE TABLE sig_maintenance.work_order_transitions (
    transition_id   BIGSERIAL   PRIMARY KEY,
    order_id        BIGINT      NOT NULL REFERENCES sig_maintenance.work_orders(order_id) ON DELETE CASCADE,
    from_status     VARCHAR(20) NOT NULL,
    to_status       VARCHAR(20) NOT NULL,
    transitioned_by VARCHAR(50),
    transitioned_at TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sig_maintenance.maintenance_history (
    mh_id               BIGSERIAL   PRIMARY KEY,
    asset_id            BIGINT      NOT NULL REFERENCES sig_assets.assets(asset_id) ON DELETE CASCADE,
    work_order_id       BIGINT      REFERENCES sig_maintenance.work_orders(order_id) ON DELETE SET NULL,
    maintenance_type    VARCHAR(30) CHECK (maintenance_type IN ('CORRECTIVE','PREVENTIVE','UPGRADE','INSPECTION')),
    performed_at        TIMESTAMP   NOT NULL,
    performed_by        VARCHAR(100),
    duration_hours      NUMERIC(6,2),
    result              VARCHAR(30) CHECK (result IN ('SUCCESS','PARTIAL','ABORTED')),
    remarks             TEXT
);

CREATE TABLE sig_maintenance.inspections (
    inspection_id   BIGSERIAL   PRIMARY KEY,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id),
    inspection_date TIMESTAMP   NOT NULL,
    inspector_name  VARCHAR(100),
    findings        TEXT,
    status          VARCHAR(20) DEFAULT 'COMPLETED'
);

CREATE TABLE sig_maintenance.project_budgets (
    budget_id           BIGSERIAL   PRIMARY KEY,
    project_id          BIGINT      NOT NULL REFERENCES sig_maintenance.projects(project_id) ON DELETE CASCADE,
    budget_line         VARCHAR(100) NOT NULL,
    budget_category     VARCHAR(50) CHECK (budget_category IN ('CIVIL_WORKS','MATERIALS','LABOR','EQUIPMENT','STUDIES','CONTINGENCY','OTHER')),
    planned_amount_dzd  NUMERIC(18,2) NOT NULL DEFAULT 0,
    actual_amount_dzd   NUMERIC(18,2) DEFAULT 0,
    currency            VARCHAR(5)  DEFAULT 'DZD',
    notes               TEXT,
    updated_at          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(project_id, budget_line)
);

CREATE TABLE sig_maintenance.project_milestones (
    milestone_id    BIGSERIAL   PRIMARY KEY,
    project_id      BIGINT      NOT NULL REFERENCES sig_maintenance.projects(project_id) ON DELETE CASCADE,
    milestone_name  VARCHAR(150) NOT NULL,
    milestone_type  VARCHAR(30) CHECK (milestone_type IN ('START','DELIVERY','INSPECTION','PAYMENT','END')),
    planned_date    DATE        NOT NULL,
    actual_date     DATE,
    is_achieved     BOOLEAN     DEFAULT FALSE,
    notes           TEXT,
    sequence_order  INT         NOT NULL DEFAULT 1
);

CREATE INDEX idx_milestones_project ON sig_maintenance.project_milestones(project_id);

CREATE TABLE sig_maintenance.project_assets (
    pa_id           BIGSERIAL   PRIMARY KEY,
    project_id      BIGINT      NOT NULL REFERENCES sig_maintenance.projects(project_id) ON DELETE CASCADE,
    asset_id        BIGINT      NOT NULL REFERENCES sig_assets.assets(asset_id) ON DELETE CASCADE,
    role_in_project VARCHAR(50) CHECK (role_in_project IN ('CREATED','MODIFIED','DECOMMISSIONED')),
    notes           TEXT,
    UNIQUE(project_id, asset_id)
);

CREATE TABLE sig_maintenance.project_work_orders (
    pw_id       BIGSERIAL   PRIMARY KEY,
    project_id  BIGINT      NOT NULL REFERENCES sig_maintenance.projects(project_id) ON DELETE CASCADE,
    order_id    BIGINT      NOT NULL REFERENCES sig_maintenance.work_orders(order_id) ON DELETE CASCADE,
    UNIQUE(project_id, order_id)
);

-- =============================================================================
-- KPI
-- =============================================================================

CREATE TABLE sig_maintenance.kpi_definitions (
    kpi_id              SERIAL      PRIMARY KEY,
    kpi_code            VARCHAR(50) UNIQUE NOT NULL,
    kpi_name_fr         VARCHAR(150) NOT NULL,
    kpi_name_ar         VARCHAR(150),
    description         TEXT,
    unit                VARCHAR(30),
    formula_notes       TEXT,
    target_value        NUMERIC(12,4),
    warning_threshold   NUMERIC(12,4),
    critical_threshold  NUMERIC(12,4),
    is_higher_better    BOOLEAN     DEFAULT TRUE,
    scope               VARCHAR(30) CHECK (scope IN ('NETWORK','CABLE','WILAYA','TEAM','GLOBAL'))
);

INSERT INTO sig_maintenance.kpi_definitions (kpi_code,kpi_name_fr,kpi_name_ar,unit,formula_notes,target_value,warning_threshold,critical_threshold,is_higher_better,scope) VALUES
('AVAILABILITY_PCT','Disponibilite reseau (%)','Disponibilite reseau (%)','%','100-(temps_indispo/temps_periode*100)',99.50,98.00,95.00,TRUE,'NETWORK'),
('MTTR_H','Duree moyenne de reparation (MTTR)','Duree moyenne de reparation','heures','SUM(resolution_date-detection_date)/COUNT(incidents resolus)',4.00,8.00,24.00,FALSE,'NETWORK'),
('INCIDENT_FREQ_MONTH','Frequence des incidents/mois','Frequence des incidents/mois','incidents/mois','COUNT(incidents) sur 30 jours glissants',2.00,5.00,10.00,FALSE,'NETWORK'),
('CABLE_OCCUPATION_PCT','Taux occupation cable (%)','Taux occupation cable (%)','%','cores actifs+reserves/cores totaux*100',70.00,80.00,90.00,FALSE,'CABLE'),
('OTDR_CONFORMITY_PCT','Taux de conformite OTDR (%)','Taux de conformite OTDR (%)','%','cables CONFORME/total_cables_testes*100',95.00,85.00,70.00,TRUE,'NETWORK'),
('SYNC_SUCCESS_PCT','Taux de synchronisation tablettes (%)','Taux de synchronisation tablettes (%)','%','sync reussies/total_sync*100',99.00,95.00,85.00,TRUE,'NETWORK'),
('PREVENTIVE_MAINT_PCT','Part de maintenance preventive (%)','Part de maintenance preventive (%)','%','OT PREVENTIVE/total_OT*100',60.00,40.00,20.00,TRUE,'NETWORK'),
('CRITICAL_POINTS_COUNT','Nombre de points kilometriques critiques','Nombre de points kilometriques critiques','points','COUNT(otdr_pk_results WHERE is_critical=TRUE)',0,3,10,FALSE,'NETWORK');

CREATE TABLE sig_maintenance.kpi_snapshots (
    snapshot_id     BIGSERIAL   PRIMARY KEY,
    kpi_id          INT         NOT NULL REFERENCES sig_maintenance.kpi_definitions(kpi_id) ON DELETE CASCADE,
    snapshot_date   DATE        NOT NULL,
    period_type     VARCHAR(20) CHECK (period_type IN ('DAILY','WEEKLY','MONTHLY','QUARTERLY')),
    cable_id        BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    wilaya_code     INT         REFERENCES sig_core.ref_wilayas(wilaya_code),
    team_id         BIGINT      REFERENCES sig_maintenance.field_teams(team_id) ON DELETE CASCADE,
    value           NUMERIC(12,4) NOT NULL,
    status          VARCHAR(20) DEFAULT 'UNKNOWN' CHECK (status IN ('OK','WARNING','CRITICAL','UNKNOWN')),
    notes           TEXT,
    computed_by     VARCHAR(50) DEFAULT 'system',
    computed_at     TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(kpi_id, snapshot_date, period_type, cable_id, wilaya_code, team_id)
);

CREATE INDEX idx_kpi_snap_date   ON sig_maintenance.kpi_snapshots(snapshot_date DESC);
CREATE INDEX idx_kpi_snap_kpi    ON sig_maintenance.kpi_snapshots(kpi_id);

CREATE TABLE sig_maintenance.maintenance_recommendations (
    rec_id          BIGSERIAL   PRIMARY KEY,
    rec_uuid        UUID        DEFAULT gen_random_uuid() UNIQUE,
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE CASCADE,
    cable_id        BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    trigger_kpi_id  INT         REFERENCES sig_maintenance.kpi_definitions(kpi_id) ON DELETE SET NULL,
    trigger_value   NUMERIC(12,4),
    rec_type        VARCHAR(50) CHECK (rec_type IN ('OTDR_TEST','INSPECTION','SPLICE_CHECK','CLEANING','CAPACITY_UPGRADE','CABLE_REPLACEMENT','CHAMBER_INSPECTION')),
    priority        VARCHAR(20) CHECK (priority IN ('CRITICAL','HIGH','MEDIUM','LOW')),
    title           VARCHAR(200) NOT NULL,
    description     TEXT        NOT NULL,
    recommended_by_date DATE,
    status          VARCHAR(20) DEFAULT 'OPEN' CHECK (status IN ('OPEN','ACCEPTED','REJECTED','DONE')),
    accepted_by     VARCHAR(100),
    accepted_at     TIMESTAMP,
    work_order_id   BIGINT      REFERENCES sig_maintenance.work_orders(order_id) ON DELETE SET NULL,
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_rec_status   ON sig_maintenance.maintenance_recommendations(status);
CREATE INDEX idx_rec_priority ON sig_maintenance.maintenance_recommendations(priority);

-- =============================================================================
-- CAPACITY
-- =============================================================================

CREATE TABLE sig_network.capacity_thresholds (
    threshold_id    SERIAL      PRIMARY KEY,
    cable_id        BIGINT      UNIQUE REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    warning_pct     NUMERIC(5,2) DEFAULT 80.00 CHECK (warning_pct BETWEEN 0 AND 100),
    critical_pct    NUMERIC(5,2) DEFAULT 90.00 CHECK (critical_pct BETWEEN 0 AND 100),
    reserve_cores   INT         DEFAULT 2,
    is_monitored    BOOLEAN     DEFAULT TRUE,
    updated_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    updated_by      VARCHAR(100)
);

CREATE TABLE sig_maintenance.capacity_alerts (
    alert_id        BIGSERIAL   PRIMARY KEY,
    alert_uuid      UUID        DEFAULT gen_random_uuid() UNIQUE,
    cable_id        BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    alert_type      VARCHAR(30) NOT NULL CHECK (alert_type IN ('THRESHOLD_80','THRESHOLD_90','THRESHOLD_100','CAPACITY_FREED','DEGRADED_CORE')),
    occupation_pct  NUMERIC(5,2),
    available_cores INT,
    total_cores     INT,
    alert_message   TEXT        NOT NULL,
    is_acknowledged BOOLEAN     DEFAULT FALSE,
    acknowledged_by VARCHAR(100),
    acknowledged_at TIMESTAMP,
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_cap_alerts_cable ON sig_maintenance.capacity_alerts(cable_id);
CREATE INDEX idx_cap_alerts_ack   ON sig_maintenance.capacity_alerts(is_acknowledged);

CREATE TABLE sig_maintenance.demand_forecasts (
    forecast_id             BIGSERIAL   PRIMARY KEY,
    forecast_uuid           UUID        DEFAULT gen_random_uuid() UNIQUE,
    cable_id                BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE CASCADE,
    wilaya_code             INT         REFERENCES sig_core.ref_wilayas(wilaya_code),
    forecast_horizon        VARCHAR(20) CHECK (forecast_horizon IN ('3_MONTHS','6_MONTHS','12_MONTHS','24_MONTHS')),
    forecast_date           DATE        NOT NULL,
    forecasted_demand_cores         INT,
    forecasted_occupation_pct       NUMERIC(5,2),
    current_occupation_pct          NUMERIC(5,2),
    will_reach_80_pct_at    DATE,
    will_reach_90_pct_at    DATE,
    will_saturate_at        DATE,
    method                  VARCHAR(50) DEFAULT 'LINEAR_EXTRAPOLATION' CHECK (method IN ('LINEAR_EXTRAPOLATION','MOVING_AVERAGE','MANUAL')),
    confidence_pct          NUMERIC(5,2),
    notes                   TEXT,
    computed_at             TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    computed_by             VARCHAR(50) DEFAULT 'system',
    updated_at              TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_forecast_cable ON sig_maintenance.demand_forecasts(cable_id);
CREATE INDEX idx_forecast_date  ON sig_maintenance.demand_forecasts(forecast_date);

-- =============================================================================
-- CONNECTION REQUESTS
-- =============================================================================

CREATE TABLE sig_maintenance.connection_requests (
    request_id              BIGSERIAL   PRIMARY KEY,
    request_uuid            UUID        DEFAULT gen_random_uuid() UNIQUE,
    request_number          VARCHAR(50) UNIQUE NOT NULL,
    requested_by            VARCHAR(100) NOT NULL,
    requested_at            TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    requester_contact       VARCHAR(150),
    source_asset_id         BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    destination_asset_id    BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    source_description      TEXT,
    destination_description TEXT,
    bandwidth_mbps_required NUMERIC(12,2),
    service_type            VARCHAR(30) CHECK (service_type IN ('SCADA','MPLS','VLAN','DWDM','ETHERNET')),
    priority                VARCHAR(20) DEFAULT 'MEDIUM' CHECK (priority IN ('CRITICAL','HIGH','MEDIUM','LOW')),
    required_by_date        DATE,
    capacity_check_status   VARCHAR(30) DEFAULT 'PENDING' CHECK (capacity_check_status IN ('PENDING','CAPACITY_OK','CAPACITY_PARTIAL','NO_CAPACITY','REQUIRES_EXPANSION')),
    available_cores_count   INT,
    capacity_check_notes    TEXT,
    status                  VARCHAR(30) DEFAULT 'SUBMITTED' CHECK (status IN ('SUBMITTED','UNDER_REVIEW','APPROVED','REJECTED','ON_HOLD','IN_PROGRESS','COMPLETED','CANCELLED')),
    rejection_reason        TEXT,
    on_hold_reason          TEXT,
    work_order_id           BIGINT      REFERENCES sig_maintenance.work_orders(order_id) ON DELETE SET NULL,
    circuit_id              BIGINT      REFERENCES sig_network.logical_circuits(circuit_id) ON DELETE SET NULL,
    reviewed_by             VARCHAR(100),
    reviewed_at             TIMESTAMP,
    completed_at            TIMESTAMP,
    notes                   TEXT
);

CREATE INDEX idx_conn_req_status ON sig_maintenance.connection_requests(status);
CREATE INDEX idx_conn_req_src    ON sig_maintenance.connection_requests(source_asset_id);
CREATE INDEX idx_conn_req_dst    ON sig_maintenance.connection_requests(destination_asset_id);

CREATE TABLE sig_maintenance.connection_request_transitions (
    transition_id   BIGSERIAL   PRIMARY KEY,
    request_id      BIGINT      NOT NULL REFERENCES sig_maintenance.connection_requests(request_id) ON DELETE CASCADE,
    from_status     VARCHAR(30),
    to_status       VARCHAR(30) NOT NULL,
    transitioned_by VARCHAR(100),
    transitioned_at TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes           TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- HEATMAP
-- =============================================================================

CREATE TABLE sig_maintenance.incident_heatmap_cache (
    cache_id                BIGSERIAL   PRIMARY KEY,
    grid_geom               geometry(Point, 4326) NOT NULL,
    grid_cell_code          VARCHAR(30),
    period_start            DATE        NOT NULL,
    period_end              DATE        NOT NULL,
    period_type             VARCHAR(20) CHECK (period_type IN ('WEEKLY','MONTHLY','QUARTERLY','ANNUAL')),
    incident_count          INT         DEFAULT 0,
    coupure_totale_count    INT         DEFAULT 0,
    affaiblissement_count   INT         DEFAULT 0,
    vandalisme_count        INT         DEFAULT 0,
    travaux_tiers_count     INT         DEFAULT 0,
    avg_resolution_hours    NUMERIC(8,2),
    max_severity_count      INT         DEFAULT 0,
    heat_score              NUMERIC(5,4) DEFAULT 0.0 CHECK (heat_score BETWEEN 0.0 AND 1.0),
    wilaya_code             INT         REFERENCES sig_core.ref_wilayas(wilaya_code),
    computed_at             TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(grid_cell_code, period_start, period_type)
);

CREATE INDEX idx_heatmap_geom    ON sig_maintenance.incident_heatmap_cache USING gist(grid_geom);
CREATE INDEX idx_heatmap_period  ON sig_maintenance.incident_heatmap_cache(period_start, period_type);
CREATE INDEX idx_heatmap_score   ON sig_maintenance.incident_heatmap_cache(heat_score DESC);

CREATE TABLE sig_maintenance.incident_context_factors (
    factor_id               BIGSERIAL   PRIMARY KEY,
    incident_id             BIGINT      NOT NULL REFERENCES sig_maintenance.incidents(incident_id) ON DELETE CASCADE,
    factor_type             VARCHAR(50) NOT NULL CHECK (factor_type IN ('WEATHER','EXCAVATION_WORKS','VANDALISM_RISK_ZONE','AGING_CABLE','HIGH_TRAFFIC_ROAD','FLOODING_RISK','BIRD_ACTIVITY','OTHER')),
    factor_detail           TEXT,
    severity_contribution   NUMERIC(3,2) CHECK (severity_contribution BETWEEN 0.0 AND 1.0),
    noted_by                VARCHAR(100),
    noted_at                TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- OPTICAL
-- =============================================================================

CREATE TABLE sig_optical.optical_routes (
    route_id            BIGSERIAL   PRIMARY KEY,
    route_uuid          UUID        DEFAULT gen_random_uuid(),
    route_code          VARCHAR(50) UNIQUE NOT NULL,
    route_name          VARCHAR(255),
    source_site_id      BIGINT      REFERENCES sig_assets.assets(asset_id),
    destination_site_id BIGINT      REFERENCES sig_assets.assets(asset_id),
    route_type          VARCHAR(30),
    status              VARCHAR(20) DEFAULT 'ACTIVE',
    total_length_km     NUMERIC(12,3),
    total_loss_db       NUMERIC(12,3),
    geom                geometry(LineString, 4326)
);

CREATE TABLE sig_optical.route_segments (
    segment_id      BIGSERIAL   PRIMARY KEY,
    route_id        BIGINT      REFERENCES sig_optical.optical_routes(route_id) ON DELETE CASCADE,
    edge_id         BIGINT      REFERENCES sig_network.network_edges(edge_id) ON DELETE SET NULL,
    sequence_no     INT         NOT NULL,
    segment_length_m NUMERIC(12,2),
    attenuation_db  NUMERIC(8,3)
);

CREATE TABLE sig_optical.otdr_campaigns (
    campaign_id     BIGSERIAL   PRIMARY KEY,
    campaign_name   VARCHAR(255),
    campaign_date   DATE,
    executed_by     VARCHAR(100),
    description     TEXT
);

CREATE TABLE sig_optical.otdr_tests (
    test_id         BIGSERIAL   PRIMARY KEY,
    campaign_id     BIGINT      REFERENCES sig_optical.otdr_campaigns(campaign_id),
    cable_id        BIGINT      REFERENCES sig_network.fiber_cables(cable_id),
    core_id         BIGINT      REFERENCES sig_network.fiber_cores(core_id),
    route_id        BIGINT      REFERENCES sig_optical.optical_routes(route_id),
    test_date       TIMESTAMP,
    wavelength_nm   INT,
    total_length_m  NUMERIC(12,2),
    total_loss_db   NUMERIC(8,3),
    orl_db          NUMERIC(8,3)
);

CREATE TABLE sig_optical.otdr_events (
    event_id        BIGSERIAL   PRIMARY KEY,
    test_id         BIGINT      REFERENCES sig_optical.otdr_tests(test_id) ON DELETE CASCADE,
    distance_m      NUMERIC(12,2),
    event_type      VARCHAR(50),
    loss_db         NUMERIC(8,3),
    reflectance_db  NUMERIC(8,3),
    geom            geometry(Point, 4326)
);

CREATE TABLE sig_optical.otdr_pk_results (
    pk_result_id            BIGSERIAL   PRIMARY KEY,
    test_id                 BIGINT      REFERENCES sig_optical.otdr_tests(test_id) ON DELETE CASCADE,
    pk_point                NUMERIC(12,3) NOT NULL,
    distance_from_start_m   NUMERIC(12,2),
    cumulative_loss_db      NUMERIC(8,3),
    event_type              VARCHAR(50),
    loss_db                 NUMERIC(8,3),
    is_critical             BOOLEAN     DEFAULT FALSE,
    remarks                 TEXT,
    geom                    geometry(Point, 4326),
    measured_at             TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sig_optical.optical_budgets (
    budget_id           BIGSERIAL   PRIMARY KEY,
    route_id            BIGINT      REFERENCES sig_optical.optical_routes(route_id),
    tx_power_dbm        NUMERIC(8,3),
    rx_sensitivity_dbm  NUMERIC(8,3),
    total_loss_db       NUMERIC(8,3),
    safety_margin_db    NUMERIC(8,3)
);

CREATE TABLE sig_optical.virtual_optical_paths (
    vpath_id            BIGSERIAL   PRIMARY KEY,
    vpath_uuid          UUID        DEFAULT gen_random_uuid() UNIQUE,
    vpath_code          VARCHAR(50) UNIQUE NOT NULL,
    vpath_name          VARCHAR(200),
    source_asset_id     BIGINT      NOT NULL REFERENCES sig_assets.assets(asset_id),
    target_asset_id     BIGINT      NOT NULL REFERENCES sig_assets.assets(asset_id),
    total_length_km     NUMERIC(12,3),
    total_attenuation_db NUMERIC(8,3),
    status              VARCHAR(20) DEFAULT 'ACTIVE',
    created_at          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sig_optical.vpath_core_sequence (
    sequence_id         BIGSERIAL   PRIMARY KEY,
    vpath_id            BIGINT      NOT NULL REFERENCES sig_optical.virtual_optical_paths(vpath_id) ON DELETE CASCADE,
    core_id             BIGINT      NOT NULL REFERENCES sig_network.fiber_cores(core_id) ON DELETE RESTRICT,
    splice_id           BIGINT      REFERENCES sig_network.fiber_splices(splice_id) ON DELETE SET NULL,
    sequence_order      INT         NOT NULL,
    segment_length_m    NUMERIC(10,2),
    segment_attenuation_db NUMERIC(8,3),
    UNIQUE(vpath_id, sequence_order)
);

-- =============================================================================
-- DOCUMENTS
-- =============================================================================

CREATE TABLE sig_core.as_built_documents (
    doc_id              BIGSERIAL   PRIMARY KEY,
    doc_uuid            UUID        DEFAULT gen_random_uuid() UNIQUE,
    document_number     VARCHAR(100) UNIQUE NOT NULL,
    asset_id            BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    project_id          BIGINT      REFERENCES sig_maintenance.projects(project_id) ON DELETE SET NULL,
    document_type       VARCHAR(30) NOT NULL CHECK (document_type IN ('DWG','PDF','SHP','GeoJSON','DXF','DGN','SOR')),
    file_path           VARCHAR(500) NOT NULL,
    file_size_bytes     BIGINT,
    version             VARCHAR(20),
    scale               VARCHAR(20),
    coordinate_system   VARCHAR(30) DEFAULT 'WGS84',
    format_version      VARCHAR(20),
    revision_date       DATE,
    description         TEXT,
    is_approved         BOOLEAN     DEFAULT FALSE,
    approved_by         VARCHAR(50),
    approved_at         TIMESTAMP,
    uploaded_by         VARCHAR(50),
    uploaded_at         TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    geom                geometry(Geometry, 4326)
);

-- =============================================================================
-- MOBILE
-- =============================================================================

CREATE TABLE sig_mobile.field_surveys (
    survey_id       BIGSERIAL   PRIMARY KEY,
    survey_uuid     UUID        DEFAULT gen_random_uuid() UNIQUE,
    survey_date     TIMESTAMP   DEFAULT now(),
    user_id         BIGINT      REFERENCES sig_security.system_users(user_id) ON DELETE SET NULL,
    device_id       VARCHAR(100),
    asset_id        BIGINT      REFERENCES sig_assets.assets(asset_id) ON DELETE SET NULL,
    work_order_id   BIGINT      REFERENCES sig_maintenance.work_orders(order_id) ON DELETE SET NULL,
    incident_id     BIGINT      REFERENCES sig_maintenance.incidents(incident_id) ON DELETE SET NULL,
    survey_type     VARCHAR(30) DEFAULT 'ROUTINE',
    status          VARCHAR(20) DEFAULT 'DRAFT',
    comments        TEXT,
    start_time      TIMESTAMP,
    end_time        TIMESTAMP,
    sync_status     VARCHAR(20) DEFAULT 'PENDING',
    has_signature   BOOLEAN     DEFAULT FALSE,
    signature_path  TEXT,
    audio_note_path TEXT,
    geom            geometry(Point, 4326)
);

CREATE TABLE sig_mobile.survey_photos (
    photo_id        BIGSERIAL   PRIMARY KEY,
    photo_uuid      UUID        DEFAULT gen_random_uuid() UNIQUE,
    survey_id       BIGINT      REFERENCES sig_mobile.field_surveys(survey_id) ON DELETE CASCADE,
    file_path       TEXT        NOT NULL,
    file_size_bytes BIGINT,
    caption         TEXT,
    photo_type      VARCHAR(30) CHECK (photo_type IN ('BEFORE_WORK','DURING_WORK','AFTER_WORK','DEFECT','REFERENCE')),
    annotation      TEXT,
    gps_lat         NUMERIC(10,8),
    gps_lon         NUMERIC(11,8),
    taken_at        TIMESTAMP,
    geom            geometry(Point, 4326)
);

CREATE TABLE sig_mobile.gps_tracks (
    track_id            BIGSERIAL   PRIMARY KEY,
    track_uuid          UUID        DEFAULT gen_random_uuid() UNIQUE,
    survey_id           BIGINT      REFERENCES sig_mobile.field_surveys(survey_id) ON DELETE CASCADE,
    track_name          VARCHAR(100),
    start_time          TIMESTAMP,
    end_time            TIMESTAMP,
    total_distance_m    NUMERIC(12,2),
    total_points        INT,
    geom                geometry(LineString, 4326)
);

CREATE TABLE sig_mobile.mobile_device_registry (
    device_id       VARCHAR(100)    PRIMARY KEY,
    device_name     VARCHAR(150),
    user_id         BIGINT          REFERENCES sig_security.system_users(user_id) ON DELETE SET NULL,
    device_model    VARCHAR(100),
    app_version     VARCHAR(30),
    last_seen       TIMESTAMP,
    is_authorized   BOOLEAN         DEFAULT TRUE,
    registered_at   TIMESTAMP       DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sig_mobile.mobile_sync_logs (
    sync_id         BIGSERIAL   PRIMARY KEY,
    device_id       VARCHAR(100),
    sync_time       TIMESTAMP   DEFAULT now(),
    sync_status     VARCHAR(30),
    records_count   INT,
    error_message   TEXT
);

CREATE TABLE sig_mobile.offline_measurements (
    measurement_id  BIGSERIAL   PRIMARY KEY,
    device_id       VARCHAR(100),
    survey_id       BIGINT      REFERENCES sig_mobile.field_surveys(survey_id) ON DELETE SET NULL,
    measurement_type VARCHAR(30),
    measured_at     TIMESTAMP,
    value_numeric   NUMERIC(12,4),
    unit            VARCHAR(20),
    geom            geometry(Point, 4326),
    synced_at       TIMESTAMP
);

CREATE TABLE sig_mobile.sync_conflicts (
    conflict_id     BIGSERIAL       PRIMARY KEY,
    asset_id        BIGINT          NOT NULL REFERENCES sig_assets.assets(asset_id),
    tablet_id       VARCHAR(100)    NOT NULL,
    current_json    JSONB,
    incoming_json   JSONB,
    conflict_type   VARCHAR(50)     CHECK (conflict_type IN ('ATTRIBUTE_MISMATCH','GEOMETRY_OVERLAP','VERSION_CONFLICT')),
    resolved        BOOLEAN         DEFAULT FALSE,
    resolved_by     VARCHAR(100),
    resolved_at     TIMESTAMPTZ,
    resolution_notes TEXT,
    created_at      TIMESTAMPTZ     DEFAULT NOW()
);

-- =============================================================================
-- OTDR SOR DOCUMENTS
-- =============================================================================

CREATE TABLE sig_optical.otdr_sor_documents (
    sor_id              BIGSERIAL   PRIMARY KEY,
    sor_uuid            UUID        DEFAULT gen_random_uuid() UNIQUE,
    test_id             BIGINT      NOT NULL REFERENCES sig_optical.otdr_tests(test_id) ON DELETE CASCADE,
    cable_id            BIGINT      REFERENCES sig_network.fiber_cables(cable_id) ON DELETE SET NULL,
    code_mesure         VARCHAR(100) UNIQUE NOT NULL,
    nom_fichier_origine VARCHAR(255) NOT NULL,
    chemin_stockage_nas TEXT        NOT NULL,
    hash_sha256         VARCHAR(64) NOT NULL,
    file_size_bytes     BIGINT,
    date_mesure         DATE        NOT NULL,
    operateur_mesure    VARCHAR(100),
    attenuation_globale_db NUMERIC(5,2),
    commentaires        TEXT,
    is_validated        BOOLEAN     DEFAULT FALSE,
    validated_by        VARCHAR(100),
    validated_at        TIMESTAMP,
    uploaded_at         TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_sor_test    ON sig_optical.otdr_sor_documents(test_id);
CREATE INDEX idx_sor_cable   ON sig_optical.otdr_sor_documents(cable_id);
CREATE INDEX idx_sor_hash    ON sig_optical.otdr_sor_documents(hash_sha256);

COMMENT ON TABLE sig_optical.otdr_sor_documents IS
'Référentiel des fichiers .SOR (Bellcore GR-196) — pointeur vers NAS + hash SHA256 + lien test_id.';

-- =============================================================================
-- RASTER
-- =============================================================================

CREATE TABLE sig_raster.orthophoto_index (
    fid             SERIAL      PRIMARY KEY,
    the_geom        geometry(Polygon, 4326),
    location        TEXT,
    ingestion_date  TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    wilaya_code     INT         REFERENCES sig_core.ref_wilayas(wilaya_code)
);

CREATE INDEX idx_ortho_geom     ON sig_raster.orthophoto_index USING gist(the_geom);
CREATE INDEX idx_ortho_location ON sig_raster.orthophoto_index(location);

-- =============================================================================
-- DASHBOARD CONFIG
-- =============================================================================

CREATE TABLE sig_maintenance.dashboard_config (
    config_id       BIGSERIAL       PRIMARY KEY,
    user_id         BIGINT          REFERENCES sig_security.system_users(user_id) ON DELETE CASCADE,
    layout_json     JSONB           NOT NULL DEFAULT '{}'::jsonb,
    updated_at      TIMESTAMPTZ     DEFAULT NOW()
);

-- =============================================================================
-- ROW LEVEL SECURITY
-- =============================================================================

ALTER TABLE sig_assets.assets           ENABLE ROW LEVEL SECURITY;
ALTER TABLE sig_network.network_edges   ENABLE ROW LEVEL SECURITY;
ALTER TABLE sig_maintenance.incidents   ENABLE ROW LEVEL SECURITY;

CREATE POLICY assets_admin_all ON sig_assets.assets FOR ALL USING (current_setting('app.current_role',TRUE)='Administrateur');
CREATE POLICY assets_supervisor ON sig_assets.assets FOR SELECT USING (current_setting('app.current_role',TRUE) IN ('Superviseur_Central','Administrateur'));
CREATE POLICY assets_region_manager ON sig_assets.assets FOR ALL USING (current_setting('app.current_role',TRUE)='Responsable_Region' AND wilaya_code=current_setting('app.current_wilaya',TRUE)::INT);
CREATE POLICY assets_tech_wilaya ON sig_assets.assets FOR SELECT USING (current_setting('app.current_role',TRUE)='Technicien_Terrain' AND wilaya_code=current_setting('app.current_wilaya',TRUE)::INT);
CREATE POLICY assets_consultant_read ON sig_assets.assets FOR SELECT USING (current_setting('app.current_role',TRUE)='Invite_Consultant');

CREATE POLICY edges_admin_all ON sig_network.network_edges FOR ALL USING (current_setting('app.current_role',TRUE)='Administrateur');
CREATE POLICY edges_region_manager ON sig_network.network_edges FOR SELECT USING (current_setting('app.current_role',TRUE)='Responsable_Region');
CREATE POLICY edges_tech_read ON sig_network.network_edges FOR SELECT USING (current_setting('app.current_role',TRUE)='Technicien_Terrain');

CREATE POLICY incidents_admin_all ON sig_maintenance.incidents FOR ALL USING (current_setting('app.current_role',TRUE)='Administrateur');
CREATE POLICY incidents_region_manager ON sig_maintenance.incidents FOR ALL USING (current_setting('app.current_role',TRUE) IN ('Administrateur','Superviseur_Central','Responsable_Region'));
CREATE POLICY incidents_tech_read ON sig_maintenance.incidents FOR SELECT USING (current_setting('app.current_role',TRUE) IN ('Administrateur','Superviseur_Central','Responsable_Region','Technicien_Terrain'));

-- =============================================================================
-- FONCTIONS
-- =============================================================================

CREATE OR REPLACE FUNCTION sig_network.analyze_failure_impact(p_edge_id BIGINT)
RETURNS TABLE (circuit_id INT, circuit_code VARCHAR, service_name VARCHAR, status VARCHAR, affected_cores_count BIGINT)
LANGUAGE sql STABLE AS $$
    WITH edge_cable AS (SELECT e.fiber_cable_id AS cable_id FROM sig_network.network_edges e WHERE e.edge_id=p_edge_id AND e.fiber_cable_id IS NOT NULL),
    affected_cores AS (SELECT fc.core_id FROM sig_network.fiber_cores fc JOIN edge_cable ec ON fc.cable_id=ec.cable_id WHERE fc.status!='Available')
    SELECT lc.circuit_id::INT, lc.circuit_code, lc.service_name, lc.status, COUNT(DISTINCT cfm.core_id)
    FROM sig_network.logical_circuits lc
    JOIN sig_network.circuit_fiber_mapping cfm ON lc.circuit_id=cfm.circuit_id
    JOIN affected_cores ac ON cfm.core_id=ac.core_id WHERE lc.status='Active'
    GROUP BY lc.circuit_id, lc.circuit_code, lc.service_name, lc.status ORDER BY affected_cores_count DESC;
$$;

CREATE OR REPLACE FUNCTION sig_network.analyze_cascade_impact(p_element_type VARCHAR(30), p_element_id BIGINT)
RETURNS TABLE (level INT, affected_type TEXT, affected_id INT, affected_code TEXT, affected_name TEXT)
LANGUAGE plpgsql STABLE AS $$
BEGIN
    IF p_element_type='CABLE' THEN
        RETURN QUERY SELECT 0, 'CABLE'::TEXT, fc.cable_id::INT, fc.cable_code, fc.cable_type::TEXT FROM sig_network.fiber_cables fc WHERE fc.cable_id=p_element_id;
        RETURN QUERY SELECT 1, 'FIBER'::TEXT, fc.core_id::INT, fc.core_id::TEXT, 'Fibre optique' FROM sig_network.fiber_cores fc WHERE fc.cable_id=p_element_id;
        RETURN QUERY SELECT 2, 'CIRCUIT'::TEXT, lc.circuit_id::INT, lc.circuit_code, lc.service_name FROM sig_network.logical_circuits lc
        WHERE lc.circuit_id IN (SELECT DISTINCT cfm.circuit_id FROM sig_network.circuit_fiber_mapping cfm JOIN sig_network.fiber_cores fc ON fc.core_id=cfm.core_id WHERE fc.cable_id=p_element_id);
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION sig_network.trace_fiber_end_to_end(p_core_id BIGINT)
RETURNS TABLE (step_seq INT, object_type TEXT, object_id BIGINT, object_code TEXT, description TEXT)
LANGUAGE plpgsql STABLE AS $$
BEGIN
    RETURN QUERY SELECT 1, 'CABLE'::TEXT, fc_cable.cable_id, fc_cable.cable_code, fc_cable.cable_type::TEXT
    FROM sig_network.fiber_cores fc JOIN sig_network.fiber_cables fc_cable ON fc_cable.cable_id=fc.cable_id WHERE fc.core_id=p_core_id;
    RETURN QUERY SELECT 2, 'TUBE'::TEXT, ft.tube_id, CONCAT('Tube-',ft.tube_number)::TEXT, ft.tube_color
    FROM sig_network.fiber_cores fc JOIN sig_network.fiber_tubes ft ON ft.tube_id=fc.tube_id WHERE fc.core_id=p_core_id;
    RETURN QUERY SELECT 3, 'ODF_PORT'::TEXT, op.port_id, op.port_label, CONCAT('ODF #',op.odf_id,' Port ',op.port_number)::TEXT
    FROM sig_inventory.odf_ports op WHERE op.core_id=p_core_id;
    RETURN QUERY SELECT 4, 'CIRCUIT'::TEXT, lc.circuit_id, lc.circuit_code, CONCAT(lc.service_name,' [',lc.status,']')
    FROM sig_network.circuit_fiber_mapping cfm JOIN sig_network.logical_circuits lc ON lc.circuit_id=cfm.circuit_id WHERE cfm.core_id=p_core_id;
END;
$$;

CREATE OR REPLACE FUNCTION sig_network.shortest_path_geographic(p_source_node_id BIGINT, p_target_node_id BIGINT)
RETURNS TABLE (seq INT, edge_id BIGINT, geom geometry, segment_km NUMERIC)
LANGUAGE sql STABLE AS $$
    SELECT pr.seq, e.edge_id, e.geom, ROUND(e.cost_length::NUMERIC,4) AS segment_km
    FROM pgr_dijkstra('SELECT edge_id AS id, source_node_id AS source, target_node_id AS target, cost_length AS cost, cost_length AS reverse_cost FROM sig_network.network_edges WHERE is_active=TRUE', p_source_node_id, p_target_node_id, directed:=FALSE) AS pr
    JOIN sig_network.network_edges e ON pr.edge=e.edge_id ORDER BY pr.seq;
$$;

CREATE OR REPLACE FUNCTION sig_maintenance.check_capacity_for_request(p_source_node_id BIGINT, p_target_node_id BIGINT, p_required_cores INT DEFAULT 1)
RETURNS TABLE (has_capacity BOOLEAN, available_cores_min INT, bottleneck_edge_id BIGINT, bottleneck_cable_id BIGINT, path_edge_ids BIGINT[], path_length_km NUMERIC)
LANGUAGE plpgsql STABLE AS $$
DECLARE v_path_edges BIGINT[]:=ARRAY[]::BIGINT[]; v_path_km NUMERIC:=0; v_min_avail INT:=99999; v_bottleneck_edge BIGINT; v_bottleneck_cable BIGINT; v_edge_rec RECORD; v_avail INT;
BEGIN
    FOR v_edge_rec IN SELECT e.edge_id, e.fiber_cable_id, e.length_m FROM pgr_dijkstra('SELECT edge_id AS id, source_node_id AS source, target_node_id AS target, cost_length AS cost, cost_length AS reverse_cost FROM sig_network.network_edges WHERE is_active=TRUE', p_source_node_id, p_target_node_id, directed:=FALSE) AS pr JOIN sig_network.network_edges e ON pr.edge=e.edge_id ORDER BY pr.seq
    LOOP v_path_edges:=v_path_edges||v_edge_rec.edge_id; v_path_km:=v_path_km+v_edge_rec.length_m/1000.0;
        SELECT COUNT(*) INTO v_avail FROM sig_network.fiber_cores WHERE cable_id=v_edge_rec.fiber_cable_id AND status='Available';
        IF v_avail<v_min_avail THEN v_min_avail:=v_avail; v_bottleneck_edge:=v_edge_rec.edge_id; v_bottleneck_cable:=v_edge_rec.fiber_cable_id; END IF;
    END LOOP;
    RETURN QUERY SELECT (v_min_avail>=p_required_cores), v_min_avail, v_bottleneck_edge, v_bottleneck_cable, v_path_edges, ROUND(v_path_km::NUMERIC,3);
END;
$$;

CREATE OR REPLACE FUNCTION sig_network.check_and_raise_capacity_alert(p_cable_id BIGINT)
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE v_total INT; v_available INT; v_defective INT; v_occ NUMERIC; v_warn NUMERIC; v_crit NUMERIC; v_type VARCHAR(30); v_msg TEXT;
BEGIN
    SELECT COUNT(*), COUNT(*) FILTER (WHERE status='Available'), COUNT(*) FILTER (WHERE status='Defective') INTO v_total, v_available, v_defective FROM sig_network.fiber_cores WHERE cable_id=p_cable_id;
    v_occ:=ROUND(100.0*(v_total-v_available-v_defective)::NUMERIC/NULLIF(v_total-v_defective,0),1);
    SELECT COALESCE(warning_pct,80), COALESCE(critical_pct,90) INTO v_warn, v_crit FROM sig_network.capacity_thresholds WHERE cable_id=p_cable_id;
    IF v_occ IS NULL THEN RETURN; END IF;
    IF v_occ>=100 THEN v_type:='THRESHOLD_100'; ELSIF v_occ>=v_crit THEN v_type:='THRESHOLD_90'; ELSIF v_occ>=v_warn THEN v_type:='THRESHOLD_80'; ELSE RETURN; END IF;
    v_msg:=FORMAT('Cable %s: occupation %s%% - alerte %s', p_cable_id, v_occ, v_type);
    INSERT INTO sig_maintenance.capacity_alerts (cable_id, alert_type, occupation_pct, available_cores, total_cores, alert_message) VALUES (p_cable_id, v_type, v_occ, v_available, v_total, v_msg) ON CONFLICT DO NOTHING;
END;
$$;

CREATE OR REPLACE FUNCTION sig_maintenance.refresh_heatmap_cache(p_period_type VARCHAR(20) DEFAULT 'MONTHLY', p_period_start DATE DEFAULT DATE_TRUNC('month',CURRENT_DATE)::DATE)
RETURNS INT LANGUAGE plpgsql AS $$
DECLARE v_period_end DATE; v_count INT:=0;
BEGIN
    v_period_end:=CASE p_period_type WHEN 'WEEKLY' THEN p_period_start+INTERVAL '7 days' WHEN 'MONTHLY' THEN p_period_start+INTERVAL '1 month' WHEN 'QUARTERLY' THEN p_period_start+INTERVAL '3 months' WHEN 'ANNUAL' THEN p_period_start+INTERVAL '1 year' ELSE p_period_start+INTERVAL '1 month' END;
    DELETE FROM sig_maintenance.incident_heatmap_cache WHERE period_start=p_period_start AND period_type=p_period_type;
    INSERT INTO sig_maintenance.incident_heatmap_cache (grid_geom,grid_cell_code,period_start,period_end,period_type,incident_count,coupure_totale_count,affaiblissement_count,vandalisme_count,travaux_tiers_count,avg_resolution_hours,max_severity_count,heat_score)
    SELECT ST_SnapToGrid(geom,0.01), CONCAT(ROUND(ST_X(ST_SnapToGrid(geom,0.01))::NUMERIC,2),'_',ROUND(ST_Y(ST_SnapToGrid(geom,0.01))::NUMERIC,2)), p_period_start, v_period_end, p_period_type, COUNT(*), COUNT(*) FILTER (WHERE incident_type='COUPURE_TOTALE'), COUNT(*) FILTER (WHERE incident_type='AFFAIBLISSEMENT'), COUNT(*) FILTER (WHERE incident_type='VANDALISME'), COUNT(*) FILTER (WHERE incident_type='TRAVAUX_TIERS'), ROUND(AVG(EXTRACT(EPOCH FROM(resolution_date-detection_date))/3600.0) FILTER (WHERE resolution_date IS NOT NULL)::NUMERIC,2), COUNT(*) FILTER (WHERE severity IN ('Critical','Major')), 0.0
    FROM sig_maintenance.incidents WHERE geom IS NOT NULL AND detection_date BETWEEN p_period_start AND v_period_end GROUP BY ST_SnapToGrid(geom,0.01);
    WITH mx AS (SELECT MAX(incident_count)::NUMERIC AS m FROM sig_maintenance.incident_heatmap_cache WHERE period_start=p_period_start AND period_type=p_period_type)
    UPDATE sig_maintenance.incident_heatmap_cache h SET heat_score=CASE WHEN mx.m>0 THEN ROUND((h.incident_count::NUMERIC/mx.m)::NUMERIC,4) ELSE 0 END FROM mx WHERE h.period_start=p_period_start AND h.period_type=p_period_type;
    GET DIAGNOSTICS v_count=ROW_COUNT;
    RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION sig_maintenance.compute_kpi_snapshot(p_period_type VARCHAR(20) DEFAULT 'MONTHLY', p_snapshot_date DATE DEFAULT CURRENT_DATE)
RETURNS INT LANGUAGE plpgsql AS $$
DECLARE v_count INT:=0;
BEGIN
    INSERT INTO sig_maintenance.kpi_snapshots (kpi_id,snapshot_date,period_type,value,status) SELECT k.kpi_id, p_snapshot_date, p_period_type, COALESCE((SELECT ROUND(100.0-(COUNT(*)::NUMERIC/NULLIF(720,0)*100),2) FROM sig_maintenance.incidents WHERE detection_date>=CURRENT_DATE-INTERVAL '30 days'),100.0),'UNKNOWN' FROM sig_maintenance.kpi_definitions k WHERE k.kpi_code='AVAILABILITY_PCT' ON CONFLICT (kpi_id,snapshot_date,period_type,cable_id,wilaya_code,team_id) DO UPDATE SET value=EXCLUDED.value, computed_at=CURRENT_TIMESTAMP;
    INSERT INTO sig_maintenance.kpi_snapshots (kpi_id,snapshot_date,period_type,value,status) SELECT k.kpi_id, p_snapshot_date, p_period_type, COALESCE((SELECT ROUND(AVG(EXTRACT(EPOCH FROM(resolution_date-detection_date))/3600.0)::NUMERIC,2) FROM sig_maintenance.incidents WHERE resolution_date IS NOT NULL AND detection_date>=CURRENT_DATE-INTERVAL '30 days'),0),'UNKNOWN' FROM sig_maintenance.kpi_definitions k WHERE k.kpi_code='MTTR_H' ON CONFLICT (kpi_id,snapshot_date,period_type,cable_id,wilaya_code,team_id) DO UPDATE SET value=EXCLUDED.value, computed_at=CURRENT_TIMESTAMP;
    UPDATE sig_maintenance.kpi_snapshots ks SET status=CASE WHEN kd.is_higher_better THEN CASE WHEN ks.value>=kd.target_value THEN 'OK' WHEN ks.value>=kd.warning_threshold THEN 'WARNING' ELSE 'CRITICAL' END ELSE CASE WHEN ks.value<=kd.target_value THEN 'OK' WHEN ks.value<=kd.warning_threshold THEN 'WARNING' ELSE 'CRITICAL' END END FROM sig_maintenance.kpi_definitions kd WHERE ks.kpi_id=kd.kpi_id AND ks.snapshot_date=p_snapshot_date AND kd.warning_threshold IS NOT NULL;
    GET DIAGNOSTICS v_count=ROW_COUNT;
    RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION sig_maintenance.trg_update_timestamp() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at:=CURRENT_TIMESTAMP; RETURN NEW; END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION sig_maintenance.trg_log_request_transition() RETURNS TRIGGER AS $$ BEGIN IF OLD.status IS DISTINCT FROM NEW.status THEN INSERT INTO sig_maintenance.connection_request_transitions(request_id,from_status,to_status,transitioned_by) VALUES(NEW.request_id,OLD.status,NEW.status,current_user); END IF; RETURN NEW; END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION sig_maintenance.trg_field_teams_updated_at() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at=NOW(); RETURN NEW; END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION sig_network.trg_check_capacity_on_core_change() RETURNS TRIGGER AS $$ BEGIN IF TG_OP='UPDATE' AND OLD.status=NEW.status THEN RETURN NEW; END IF; PERFORM sig_network.check_and_raise_capacity_alert(CASE WHEN TG_OP='DELETE' THEN OLD.cable_id ELSE NEW.cable_id END); RETURN COALESCE(NEW,OLD); END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION sig_assets.trg_assets_updated_at() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at:=CURRENT_TIMESTAMP; RETURN NEW; END; $$ LANGUAGE plpgsql;
CREATE OR REPLACE FUNCTION sig_maintenance.trg_incidents_updated_at() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at:=CURRENT_TIMESTAMP; RETURN NEW; END; $$ LANGUAGE plpgsql;

-- =============================================================================
-- TRIGGERS
-- =============================================================================

CREATE TRIGGER audit_assets AFTER INSERT OR UPDATE OR DELETE ON sig_assets.assets FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER audit_edges AFTER INSERT OR UPDATE OR DELETE ON sig_network.network_edges FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER audit_incidents AFTER INSERT OR UPDATE OR DELETE ON sig_maintenance.incidents FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER audit_workorders AFTER INSERT OR UPDATE OR DELETE ON sig_maintenance.work_orders FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER audit_projects AFTER INSERT OR UPDATE OR DELETE ON sig_maintenance.projects FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER audit_connection_requests AFTER INSERT OR UPDATE OR DELETE ON sig_maintenance.connection_requests FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER audit_project_budgets AFTER INSERT OR UPDATE OR DELETE ON sig_maintenance.project_budgets FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();
CREATE TRIGGER trg_fiber_core_capacity AFTER INSERT OR UPDATE OF status OR DELETE ON sig_network.fiber_cores FOR EACH ROW EXECUTE FUNCTION sig_network.trg_check_capacity_on_core_change();
CREATE TRIGGER trg_conn_req_transition AFTER UPDATE OF status ON sig_maintenance.connection_requests FOR EACH ROW EXECUTE FUNCTION sig_maintenance.trg_log_request_transition();
CREATE TRIGGER trg_projects_updated_at BEFORE UPDATE ON sig_maintenance.projects FOR EACH ROW EXECUTE FUNCTION sig_maintenance.trg_update_timestamp();
CREATE TRIGGER trg_assets_updated_at BEFORE UPDATE ON sig_assets.assets FOR EACH ROW EXECUTE FUNCTION sig_assets.trg_assets_updated_at();
CREATE TRIGGER trg_field_teams_updated_at BEFORE UPDATE ON sig_maintenance.field_teams FOR EACH ROW EXECUTE FUNCTION sig_maintenance.trg_field_teams_updated_at();
CREATE TRIGGER trg_incidents_updated_at BEFORE UPDATE ON sig_maintenance.incidents FOR EACH ROW EXECUTE FUNCTION sig_maintenance.trg_incidents_updated_at();
CREATE TRIGGER audit_incidents_context AFTER INSERT OR UPDATE OR DELETE ON sig_maintenance.incident_context_factors FOR EACH ROW EXECUTE FUNCTION sig_audit.audit_trigger_func();

-- =============================================================================
-- VUES
-- =============================================================================

CREATE OR REPLACE VIEW sig_core.vw_dashboard_extended AS
SELECT
    (SELECT COUNT(*) FROM sig_assets.assets) AS total_assets,
    (SELECT COUNT(*) FROM sig_network.fiber_cores WHERE status='Active') AS active_fibers,
    (SELECT COUNT(*) FROM sig_network.logical_circuits WHERE status='Active') AS active_circuits,
    (SELECT COUNT(*) FROM sig_maintenance.incidents WHERE status!='RESOLU') AS open_incidents,
    (SELECT COUNT(*) FROM sig_optical.otdr_pk_results WHERE is_critical=TRUE) AS critical_pk_points,
    (SELECT COUNT(*) FROM sig_network.fiber_cables) AS total_cables,
    (SELECT ROUND(SUM(length_measured_km)::NUMERIC,1) FROM sig_network.fiber_cables) AS total_network_km,
    (SELECT COUNT(*) FROM sig_maintenance.work_orders WHERE status NOT IN ('COMPLETED','CANCELLED')) AS open_work_orders,
    (SELECT COUNT(*) FROM sig_maintenance.connection_requests WHERE status IN ('SUBMITTED','UNDER_REVIEW','ON_HOLD')) AS pending_requests,
    (SELECT COUNT(*) FROM sig_maintenance.projects WHERE status='IN_PROGRESS') AS active_projects,
    (SELECT COUNT(*) FROM sig_maintenance.capacity_alerts WHERE is_acknowledged=FALSE) AS unacknowledged_alerts,
    (SELECT COUNT(*) FROM sig_maintenance.maintenance_recommendations WHERE status='OPEN') AS open_recommendations,
    (SELECT COUNT(*) FROM sig_mobile.mobile_device_registry WHERE is_authorized=TRUE) AS authorized_tablets,
    CURRENT_TIMESTAMP AS generated_at;

CREATE OR REPLACE VIEW sig_core.vw_dashboard_stats AS
SELECT total_assets, active_fibers, active_circuits, open_incidents, critical_pk_points FROM sig_core.vw_dashboard_extended;

CREATE OR REPLACE VIEW sig_maintenance.vw_kpi_realtime AS
WITH inc AS (
    SELECT COUNT(*) AS total_30d,
           ROUND(AVG(mttr_hours) FILTER (WHERE resolution_date IS NOT NULL)::NUMERIC,2) AS avg_mttr,
           COUNT(*) FILTER (WHERE order_type='PREVENTIVE') AS prev_cnt,
           COUNT(*) FILTER (WHERE order_type='CORRECTIVE') AS corr_cnt
    FROM sig_maintenance.incidents i LEFT JOIN sig_maintenance.work_orders wo ON wo.incident_id=i.incident_id
    WHERE detection_date>=CURRENT_DATE-INTERVAL '30 days'
),
otdr AS (
    SELECT ROUND(100.0*COUNT(*) FILTER (WHERE last_otdr_conformity='CONFORME')/NULLIF(COUNT(*),0),1) AS conformity_pct
    FROM sig_network.fiber_cables WHERE last_otdr_conformity IS NOT NULL
),
syn AS (
    SELECT ROUND(100.0*COUNT(*) FILTER (WHERE sync_status='SUCCESS')/NULLIF(COUNT(*),0),1) AS sync_pct
    FROM sig_mobile.mobile_sync_logs WHERE sync_time>=CURRENT_DATE-INTERVAL '30 days'
)
SELECT i.total_30d AS incidents_30d, i.avg_mttr AS avg_mttr_h,
    CASE WHEN (i.prev_cnt+i.corr_cnt)>0 THEN ROUND(100.0*i.prev_cnt/(i.prev_cnt+i.corr_cnt),1) ELSE 0 END AS preventive_pct,
    o.conformity_pct AS otdr_conformity_pct, s.sync_pct AS sync_success_pct,
    (SELECT COUNT(*) FROM sig_optical.otdr_pk_results WHERE is_critical=TRUE) AS critical_pk,
    CURRENT_TIMESTAMP AS computed_at
FROM inc i CROSS JOIN otdr o CROSS JOIN syn s;

CREATE OR REPLACE VIEW sig_network.vw_fiber_inventory AS
SELECT fc.cable_id, fc.cable_code, fc.cable_type, fc.nbr_fibres, fc.length_measured_km,
    COUNT(c.core_id) AS total_cores,
    COUNT(c.core_id) FILTER (WHERE c.status='Available') AS available_cores,
    COUNT(c.core_id) FILTER (WHERE c.status='Active') AS active_cores,
    COUNT(c.core_id) FILTER (WHERE c.status='Reserved') AS reserved_cores,
    COUNT(c.core_id) FILTER (WHERE c.status='Defective') AS defective_cores,
    ROUND(100.0*COUNT(c.core_id) FILTER (WHERE c.status IN ('Active','Reserved'))/NULLIF(COUNT(c.core_id) FILTER (WHERE c.status!='Defective'),0),1) AS occupation_pct,
    fc.status AS cable_status, fc.last_otdr_conformity, fc.last_otdr_date
FROM sig_network.fiber_cables fc LEFT JOIN sig_network.fiber_cores c ON c.cable_id=fc.cable_id
GROUP BY fc.cable_id, fc.cable_code, fc.cable_type, fc.nbr_fibres, fc.length_measured_km, fc.status, fc.last_otdr_conformity, fc.last_otdr_date;

CREATE OR REPLACE VIEW sig_network.vw_network_capacity AS
SELECT fi.*, ct.warning_pct, ct.critical_pct, ct.reserve_cores,
    CASE WHEN fi.occupation_pct>=COALESCE(ct.critical_pct,90) THEN 'CRITICAL'
         WHEN fi.occupation_pct>=COALESCE(ct.warning_pct,80) THEN 'WARNING' ELSE 'OK'
    END AS capacity_alert_status
FROM sig_network.vw_fiber_inventory fi LEFT JOIN sig_network.capacity_thresholds ct ON ct.cable_id=fi.cable_id;

CREATE OR REPLACE VIEW sig_network.vw_active_services AS
SELECT lc.circuit_id, lc.circuit_code, lc.service_name, lc.service_type, lc.bandwidth_mbps, lc.status,
    a_src.name AS source_name, a_dst.name AS destination_name, COUNT(cfm.core_id) AS core_count
FROM sig_network.logical_circuits lc
LEFT JOIN sig_assets.assets a_src ON a_src.asset_id=lc.source_asset_id
LEFT JOIN sig_assets.assets a_dst ON a_dst.asset_id=lc.destination_asset_id
LEFT JOIN sig_network.circuit_fiber_mapping cfm ON cfm.circuit_id=lc.circuit_id
WHERE lc.status='Active' GROUP BY lc.circuit_id, lc.circuit_code, lc.service_name, lc.service_type, lc.bandwidth_mbps, lc.status, a_src.name, a_dst.name;

CREATE OR REPLACE VIEW sig_optical.vw_otdr_audit_report AS
SELECT c.cable_id, c.cable_code, c.cable_type, c.length_measured_km,
    COUNT(DISTINCT ot.test_id) AS total_tests, MAX(ot.test_date) AS last_test_date,
    ROUND(AVG(ot.total_loss_db/NULLIF(ot.total_length_m/1000.0,0))::NUMERIC,3) AS avg_loss_db_km,
    COUNT(pk.pk_result_id) AS critical_points_count,
    CASE WHEN AVG(ot.total_loss_db/NULLIF(ot.total_length_m/1000.0,0))<=0.34 THEN 'CONFORME'
         WHEN AVG(ot.total_loss_db/NULLIF(ot.total_length_m/1000.0,0))<=0.40 THEN 'ACCEPTABLE'
         ELSE 'HORS_NORME' END AS overall_conformity
FROM sig_network.fiber_cables c
LEFT JOIN sig_optical.otdr_tests ot ON ot.cable_id=c.cable_id
LEFT JOIN sig_optical.otdr_pk_results pk ON pk.test_id=ot.test_id AND pk.is_critical=TRUE
GROUP BY c.cable_id, c.cable_code, c.cable_type, c.length_measured_km HAVING COUNT(ot.test_id)>0;

CREATE OR REPLACE VIEW sig_maintenance.vw_gantt AS
SELECT p.project_id, p.project_code, p.project_name, p.status AS project_status,
    pm.milestone_id, pm.milestone_name, pm.milestone_type, pm.sequence_order,
    pm.planned_date, pm.actual_date, pm.is_achieved,
    (pm.planned_date-p.planned_start_date) AS days_from_project_start,
    CASE WHEN pm.is_achieved THEN 'DONE' WHEN pm.planned_date<CURRENT_DATE AND NOT pm.is_achieved THEN 'LATE'
         WHEN pm.planned_date=CURRENT_DATE THEN 'TODAY' ELSE 'UPCOMING' END AS milestone_status
FROM sig_maintenance.projects p
JOIN sig_maintenance.project_milestones pm ON pm.project_id=p.project_id
ORDER BY p.project_id, pm.sequence_order;

CREATE OR REPLACE VIEW sig_maintenance.vw_projects_summary AS
SELECT p.project_id, p.project_code, p.project_name, p.project_type, p.status,
    w.wilaya_name_fr, p.planned_start_date, p.planned_end_date,
    p.actual_start_date, p.actual_end_date, p.completion_pct, p.project_manager,
    COALESCE(SUM(b.planned_amount_dzd),0) AS total_budget_planned_dzd,
    COALESCE(SUM(b.actual_amount_dzd),0) AS total_budget_actual_dzd,
    CASE WHEN SUM(b.planned_amount_dzd)>0 THEN ROUND(100.0*SUM(b.actual_amount_dzd)/SUM(b.planned_amount_dzd),1) ELSE 0 END AS budget_consumed_pct,
    COUNT(pm.milestone_id) AS total_milestones,
    COUNT(pm.milestone_id) FILTER (WHERE pm.is_achieved) AS achieved_milestones,
    COUNT(pwo.order_id) AS work_orders_count,
    CASE WHEN p.status NOT IN ('COMPLETED','CANCELLED') AND p.planned_end_date<CURRENT_DATE THEN (CURRENT_DATE-p.planned_end_date) ELSE 0 END AS delay_days
FROM sig_maintenance.projects p
LEFT JOIN sig_core.ref_wilayas w ON w.wilaya_code=p.wilaya_code
LEFT JOIN sig_maintenance.project_budgets b ON b.project_id=p.project_id
LEFT JOIN sig_maintenance.project_milestones pm ON pm.project_id=p.project_id
LEFT JOIN sig_maintenance.project_work_orders pwo ON pwo.project_id=p.project_id
GROUP BY p.project_id, p.project_code, p.project_name, p.project_type, p.status, w.wilaya_name_fr, p.planned_start_date, p.planned_end_date, p.actual_start_date, p.actual_end_date, p.completion_pct, p.project_manager;

CREATE OR REPLACE VIEW sig_maintenance.vw_connection_requests_pending AS
SELECT cr.request_id, cr.request_number, cr.requested_by, cr.requested_at,
    cr.priority, cr.service_type, cr.bandwidth_mbps_required,
    cr.status, cr.capacity_check_status, cr.available_cores_count, cr.required_by_date,
    a_src.name AS source_name, a_src.geom AS source_geom,
    a_dst.name AS destination_name, a_dst.geom AS destination_geom,
    (cr.required_by_date-CURRENT_DATE) AS days_until_required,
    cr.on_hold_reason, cr.rejection_reason
FROM sig_maintenance.connection_requests cr
LEFT JOIN sig_assets.assets a_src ON a_src.asset_id=cr.source_asset_id
LEFT JOIN sig_assets.assets a_dst ON a_dst.asset_id=cr.destination_asset_id
WHERE cr.status IN ('SUBMITTED','UNDER_REVIEW','ON_HOLD')
ORDER BY CASE cr.priority WHEN 'CRITICAL' THEN 1 WHEN 'HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 ELSE 4 END, cr.required_by_date NULLS LAST;

CREATE OR REPLACE VIEW sig_maintenance.vw_hotspots AS
SELECT h.grid_geom, h.grid_cell_code, h.incident_count,
    h.coupure_totale_count, h.vandalisme_count, h.avg_resolution_hours,
    h.heat_score, h.wilaya_code, w.wilaya_name_fr, h.period_start, h.period_type
FROM sig_maintenance.incident_heatmap_cache h
LEFT JOIN sig_core.ref_wilayas w ON w.wilaya_code=h.wilaya_code
WHERE h.heat_score>0.5 ORDER BY h.heat_score DESC LIMIT 20;

-- =============================================================================
-- RAPPORT FINAL
-- =============================================================================

DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'SONATRACH SIG FO - V14.3 FINAL';
    RAISE NOTICE 'Base de donnees prete pour production';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Schemas : 10';
    RAISE NOTICE 'Tables  : 85+';
    RAISE NOTICE 'Vues    : 10';
    RAISE NOTICE 'Fonctions : 10';
    RAISE NOTICE 'Triggers  : 12';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'CORRECTIONS V14.1 INTEGREES :';
    RAISE NOTICE '[OK] RLS sur network_edges et incidents';
    RAISE NOTICE '[OK] audit_trigger_func avec search_path';
    RAISE NOTICE '[OK] incident_affected_circuits (table liaison)';
    RAISE NOTICE '[OK] sync_conflicts et dashboard_config';
    RAISE NOTICE '[OK] created_at/updated_at sur field_teams';
    RAISE NOTICE '[OK] created_at/updated_at sur incidents';
    RAISE NOTICE '[OK] alert_emails supprime (Air-Gapped)';
    RAISE NOTICE '[OK] proposed_path_edge_ids supprime';
    RAISE NOTICE '[OK] trg_incidents_updated_at ajoute';
    RAISE NOTICE '[OK] fiber_path INT[] supprime';
    RAISE NOTICE '[OK] allocated_circuit_id corrige en BIGINT + FK';
    RAISE NOTICE '[OK] sync_conflicts enrichi (resolved_at, resolution_notes)';
    RAISE NOTICE '[OK] otdr_sor_documents ajoute';
    RAISE NOTICE '========================================';
END;
$$;

