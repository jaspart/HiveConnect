-- UUID extention
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- custom format validation for phone numbers
CREATE DOMAIN PHONE_NUMBER AS text CHECK(
    octet_length(VALUE)
        BETWEEN 1/*+*/ + 8  --https://tinyurl.com/5c2awf9u
            AND 1/*+*/ + 15 --https://tinyurl.com/2svfw3j8 and https://tinyurl.com/ycxbp9y2
                       + 3  --reserved for depersonalization
    AND VALUE ~ '^\+\d+$' --international E.164 format
);

-- complex (appartment complex) table
CREATE TABLE complex (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    name TEXT NOT NULL,
	city TEXT NOT NULL,
	zip TEXT NOT NULL,
	street TEXT NOT NULL,
	country TEXT NOT NULL,
	logo TEXT NOT NULL,
	primary_color VARCHAR ( 7 ) NOT NULL,
	secondary_color VARCHAR ( 7 ) NOT NULL,
	background VARCHAR ( 7 ) NOT NULL,
    last_login TIMESTAMP,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- building table (part of an appartment complex)
CREATE TABLE building (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    complex_id BIGINT,
	building_address TEXT NOT NULL,
	building_number TEXT,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT fk_building_complex FOREIGN KEY(complex_id) REFERENCES complex(id)
);

-- unit table (part of a building)
CREATE TABLE unit (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    building_id BIGINT,
	unit_code TEXT NOT NULL,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT fk_unit_building FOREIGN KEY(building_id) REFERENCES building(id)
);

-- user table (part of a unit)
CREATE TABLE public.user (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    unit_id BIGINT,
	email TEXT UNIQUE NOT NULL,
	firstname TEXT NOT NULL,
	lastname TEXT NOT NULL,
    picture TEXT UNIQUE,
    device_id UUID,
    phone PHONE_NUMBER NOT NULL,
    visitor_date TIMESTAMP,
    request_date TIMESTAMP,
    announcement_date TIMESTAMP,
    advertisement_date TIMESTAMP,
    renting_date TIMESTAMP,
    event_date TIMESTAMP,
    document_date TIMESTAMP,
    ws_connection_id TEXT,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_unit FOREIGN KEY(unit_id) REFERENCES unit(id)
);

CREATE TABLE visitor (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id BIGINT,
    car_plate TEXT NOT NULL,
 	firstname TEXT NOT NULL,
	lastname TEXT NOT NULL,
	status TEXT NOT NULL,
    start_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_visitor_user FOREIGN KEY(user_id) REFERENCES public.user(id)
);

-- user request to management
CREATE TABLE type (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    entity_type TEXT NOT NULL,
    entity_id BIGINT NOT NULL,
    name TEXT NOT NULL, -- request type name 
    created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE request (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id BIGINT,
    type_id BIGINT NOT NULL,
    status TEXT NOT NULL, -- CREATED, VIEWED, SCHEDULED, PROCEEDING, FIXED, CANCELLED
    content TEXT NOT NULL,
    pictures JSONB,
    documents JSONB,
    followup JSONB,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_request_user FOREIGN KEY(user_id) REFERENCES public.user(id),
    CONSTRAINT fk_request_type FOREIGN KEY(type_id) REFERENCES type(id)
);

CREATE TABLE announcement (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    complex_id BIGINT,
    type TEXT NOT NULL, -- ALERT, INFO, MEETING, 
    type_id BIGINT NOT NULL,
    content TEXT NOT NULL,
    picture TEXT NOT NULL,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_building_complex FOREIGN KEY(complex_id) REFERENCES complex(id),
    CONSTRAINT fk_request_type FOREIGN KEY(type_id) REFERENCES type(id)
);

CREATE TABLE advertisement (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id BIGINT,
    content TEXT NOT NULL,
    pictures JSONB,
    entity_type TEXT NOT NULL,
    entity_id BIGINT NOT NULL,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_advertisement_user FOREIGN KEY(user_id) REFERENCES public.user(id)
);

CREATE TABLE amenity (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    complex_id BIGINT NOT NULL,
    name TEXT NOT NULL,
    rentable BOOLEAN DEFAULT false,
    price BIGINT NOT NULL DEFAULT 0,
    period INTERVAL NOT NULL DEFAULT '1 hour',
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_amenity_complex FOREIGN KEY(complex_id) REFERENCES complex(id)
);

CREATE TABLE renting (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    amenity_id BIGINT,
    price BIGINT NOT NULL DEFAULT 0,
    start_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_renting_amenity FOREIGN KEY(amenity_id) REFERENCES amenity(id)
);

CREATE TABLE event (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	renting_id BIGINT,
    total_price BIGINT NOT NULL DEFAULT 0,
    ticket_price BIGINT NOT NULL DEFAULT 0,
    ticket_count BIGINT NOT NULL DEFAULT 0,
    start_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    entity_type TEXT,
    entity_id BIGINT,
	created_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_renting_event FOREIGN KEY(renting_id) REFERENCES renting(id)
);


-- ideas for more tables
-------------------------
-- alert (user->admin, picture, place, event, status [alert, request, question])
-- communication (admin->user, picture, place, event, status)
-- document (attached to unit?... hoa_bill, ...)
-- petites annonces = advertisement
-- 
-- guest_invite (code, time window, license place, first/last name, unit)
-- renting (place, reservable, free?, ...)
--      - "your appartment",
--      - indoor swimming pool,
--      - gazibo 1,
--      - gazibo 3,
--      - party room building 1,
--      - party room build 3,
--      - community center,
--      - market
--      - park building 1
-- reservation (place, approval, paid?, )
-- event (+ reservation)
