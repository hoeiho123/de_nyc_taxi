with trips as (

    select *
    from {{ ref('stg_yellow_trips') }}

),

payment_types as (

    select *
    from {{ ref('payment_type_lookup') }}

),

deduplicated as (

    select
        *,
        row_number() over (
            partition by
                vendor_id,
                pickup_datetime,
                pickup_location_id
            order by
                dropoff_datetime
        ) as rn

    from trips

)

select

    {{ dbt_utils.generate_surrogate_key([
        'vendor_id',
        'pickup_datetime',
        'pickup_location_id'
    ]) }} as trip_id,

    vendor_id,
    {{ get_vendor_data('vendor_id') }} as vendor_name,

    rate_code_id,

    pickup_location_id,
    dropoff_location_id,

    pickup_datetime,
    dropoff_datetime,

    {{ get_trip_duration_minutes(
        'pickup_datetime',
        'dropoff_datetime'
    ) }} as trip_duration_minutes,

    passenger_count,
    trip_distance,
    store_and_fwd_flag,

    fare_amount,
    extra,
    mta_tax,
    tip_amount,
    tolls_amount,
    improvement_surcharge,
    total_amount,

    coalesce(trips.payment_type, 0) as payment_type,
    coalesce(payment_types.description, 'Unknown') as payment_type_description,

    batch_month

from deduplicated as trips

left join payment_types
    on coalesce(trips.payment_type, 0) = payment_types.payment_type

where rn = 1