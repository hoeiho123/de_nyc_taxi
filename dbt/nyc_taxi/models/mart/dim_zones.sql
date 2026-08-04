-- Dimension table for NYC Taxi Zones.
-- Built from the taxi_zone_lookup seed.
-- Provides descriptive geographic information for pickup and dropoff locations.

select
    locationid as location_id,
    borough,
    zone,
    service_zone

from {{ ref('taxi_zone_lookup') }}