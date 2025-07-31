@AbapCatalog.sqlViewName: 'ZIBOOKINGJLS'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Booking'
define view ZI_BOOKING_JLS
  as select from zbooking_jls
  association to parent ZI_TRAVEL_JLS as _Travel on $projection.travel_uuid = _Travel.travel_uuid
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
  _Travel
}
