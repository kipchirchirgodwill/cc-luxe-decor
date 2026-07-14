CREATE DATABASE cc_luxe_decor;
USE cc_luxe_decor;

CREATE TABLE services (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    name              VARCHAR(100)    NOT NULL,
    slug              VARCHAR(120)    NOT NULL UNIQUE,
    short_description TEXT            NOT NULL,
    starting_price    DECIMAL(10,2)   NULL,           
    display_order     INT             NOT NULL DEFAULT 0,
    is_active         BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at        TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);


CREATE TABLE gallery_images (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    service_id    INT             NULL,
    image_url     VARCHAR(500)    NOT NULL,
    caption       VARCHAR(255)    NULL,
    display_order INT             NOT NULL DEFAULT 0,
    is_featured   BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gallery_service 
        FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE SET NULL
);


CREATE TABLE clients (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    full_name  VARCHAR(150) NOT NULL,
    email      VARCHAR(150) NULL,
    phone      VARCHAR(30)  NULL,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_client_email (email)
);


CREATE TABLE inquiries (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    client_id   INT             NULL,
    full_name   VARCHAR(150)    NOT NULL,
    email       VARCHAR(150)    NULL,
    phone       VARCHAR(30)     NULL,
    event_date  DATE            NULL,
    service_id  INT             NULL,
    message     TEXT            NOT NULL,
    status      ENUM('new','contacted','quoted','won','lost') NOT NULL DEFAULT 'new',
    created_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_inquiry_client 
        FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL,
    CONSTRAINT fk_inquiry_service 
        FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE SET NULL
);


CREATE TABLE bookings (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    inquiry_id    INT             NULL,
    client_id     INT             NOT NULL,
    service_id    INT             NOT NULL,
    event_date    DATE            NOT NULL,
    venue_address VARCHAR(255)    NULL,
    total_price   DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    deposit_paid  DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    status        ENUM('pending','confirmed','completed','cancelled') NOT NULL DEFAULT 'pending',
    notes         TEXT            NULL,
    created_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_booking_inquiry 
        FOREIGN KEY (inquiry_id) REFERENCES inquiries(id) ON DELETE SET NULL,
    CONSTRAINT fk_booking_client 
        FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE RESTRICT,
    CONSTRAINT fk_booking_service 
        FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT
);


CREATE TABLE testimonials (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    client_id    INT             NULL,
    client_name  VARCHAR(150)    NOT NULL,
    quote        TEXT            NOT NULL,
    rating       TINYINT         NOT NULL DEFAULT 5 CHECK (rating BETWEEN 1 AND 5),
    is_published BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at   TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_testimonial_client 
        FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL
);


CREATE TABLE admin_users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login    TIMESTAMP    NULL
);


CREATE INDEX idx_inquiries_status     ON inquiries(status);
CREATE INDEX idx_inquiries_event_date ON inquiries(event_date);
CREATE INDEX idx_bookings_event_date  ON bookings(event_date);
CREATE INDEX idx_bookings_status      ON bookings(status);
CREATE INDEX idx_gallery_service      ON gallery_images(service_id);


INSERT INTO services (name, slug, short_description, display_order) VALUES
('Romantic Room Set-ups', 'romantic-room-setups',
 'Curated floral and candlelit experiences for dates and anniversaries.', 1),

('Proposal Surprises', 'proposal-surprises',
 'The perfect backdrop for your "Yes" moment, styled to perfection.', 2),

('Intimate Event Styling', 'intimate-event-styling',
 'Bespoke decor for birthdays and small private gatherings.', 3),

('Welcome Home', 'welcome-home',
 'Thoughtful and grand decorations for a memorable return.', 4);