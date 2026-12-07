-- Données entièrement fictives pour le labo de continuité de service.
CREATE TABLE IF NOT EXISTS demo_assets (
    id SERIAL PRIMARY KEY,
    asset_code VARCHAR(32) NOT NULL UNIQUE,
    service_name VARCHAR(64) NOT NULL,
    environment VARCHAR(16) NOT NULL,
    status VARCHAR(16) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO demo_assets (asset_code, service_name, environment, status) VALUES
    ('CTRL-2026', 'annuaire-interne-demo', 'lab', 'actif'),
    ('SRV-DEMO-01', 'impression-reseau-demo', 'lab', 'actif'),
    ('SRV-DEMO-02', 'stockage-fichiers-demo', 'lab', 'actif'),
    ('SRV-DEMO-03', 'sauvegarde-locale-demo', 'lab', 'actif'),
    ('SRV-DEMO-04', 'supervision-demo', 'lab', 'actif')
ON CONFLICT (asset_code) DO NOTHING;
