@AbapCatalog.sqlViewName: 'ZITRAVELJLS'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Travel'
define root view ZI_TRAVEL_JLS
  as select from ztravel_jls
  composition [0..*] of ZI_BOOKING_JLS as _Booking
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
  _Booking
}
