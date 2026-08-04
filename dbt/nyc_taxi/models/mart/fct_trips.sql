{{
  config(
    materialized='incremental',
    unique_key='trip_id',
    incremental_strategy='merge',
    on_schema_change='append_new_columns'
  )
}}

-- Fact table containing enriched yellow taxi trips.
-- Joins trip records with taxi zone dimensions for analytical reporting.

select

    -- Trip identifiers
    trips.trip_id,
    trips.vendor_id,
    trips.vendor_name,
    trips.rate_code_id,

    -- Pickup location
    trips.pickup_location_id,
    pz.borough as pickup_borough,
    pz.zone as pickup_zone,
    pz.service_zone as pickup_service_zone,

    -- Dropoff location
    trips.dropoff_location_id,
    dz.borough as dropoff_borough,
    dz.zone as dropoff_zone,
    dz.service_zone as dropoff_service_zone,

    -- Trip timestamps
    trips.pickup_datetime,
    trips.dropoff_datetime,
    trips.trip_duration_minutes,

    -- Trip details
    trips.store_and_fwd_flag,
    trips.passenger_count,
    trips.trip_distance,

    -- Payment
    trips.fare_amount,
    trips.extra,
    trips.mta_tax,
    trips.tip_amount,
    trips.tolls_amount,
    trips.improvement_surcharge,
    trips.total_amount,

    trips.payment_type,
    trips.payment_type_description,

    -- Lineage
    trips.batch_month

from {{ ref('int_trips') }} as trips

left join {{ ref('dim_zones') }} as pz
    on trips.pickup_location_id = pz.location_id

left join {{ ref('dim_zones') }} as dz
    on trips.dropoff_location_id = dz.location_id

{% if is_incremental() %}
where trips.pickup_datetime >
(
    select coalesce(max(pickup_datetime), '1900-01-01')
    from {{ this }}
)
{% endif %}