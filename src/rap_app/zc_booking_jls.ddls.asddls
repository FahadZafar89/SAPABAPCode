@EndUserText.label: 'Booking Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view ZC_BOOKING_JLS
  as projection on ZI_BOOKING_JLS
{
  key booking_uuid,
  travel_uuid,
  booking_id,
  booking_date,
  customer_id,
  carrier_id,
  connection_id,
  flight_date,
  flight_price,
  currency_code,
  booking_status,
  /* Associations */
  _Travel : redirected to parent ZC_TRAVEL_JLS
}
