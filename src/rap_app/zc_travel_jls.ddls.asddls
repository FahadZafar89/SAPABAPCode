@EndUserText.label: 'Travel Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view ZC_TRAVEL_JLS
  provider contract transactional_query
  as projection on ZI_TRAVEL_JLS
{
  key travel_uuid,
  travel_id,
  agency_id,
  customer_id,
  begin_date,
  end_date,
  booking_fee,
  total_price,
  currency_code,
  description,
  overall_status,
  created_by,
  created_at,
  last_changed_by,
  last_changed_at,
  /* Associations */
  _Booking : redirected to composition child ZC_BOOKING_JLS
}
