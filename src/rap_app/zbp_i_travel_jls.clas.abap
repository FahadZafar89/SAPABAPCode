CLASS zbp_i_travel_jls DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF ZI_TRAVEL_JLS.
ENDCLASS.

CLASS zbp_i_travel_jls IMPLEMENTATION.
ENDCLASS.

CLASS lhc_Travel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Travel RESULT result.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION Travel~approve RESULT result.

    METHODS reject FOR MODIFY
      IMPORTING keys FOR ACTION Travel~reject RESULT result.
ENDCLASS.

CLASS lhc_Travel IMPLEMENTATION.
  METHOD get_instance_features.
    READ ENTITIES OF zi_travel_jls IN LOCAL MODE
      ENTITY Travel
        FIELDS ( overall_status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(travels).

    result =
      VALUE #(
        FOR travel IN travels
        LET is_approved = COND #( WHEN travel-overall_status = 'A' THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
            is_rejected = COND #( WHEN travel-overall_status = 'X' THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
        IN
        ( %tky                 = travel-%tky
          %action-approve      = is_approved
          %action-reject       = is_rejected
        )
      ).
  ENDMETHOD.

  METHOD approve.
    MODIFY ENTITIES OF zi_travel_jls IN LOCAL MODE
      ENTITY Travel
        UPDATE
          FIELDS ( overall_status )
          WITH VALUE #( FOR key IN keys ( %tky = key-%tky  overall_status = 'A' ) ).

    READ ENTITIES OF zi_travel_jls IN LOCAL MODE
      ENTITY Travel
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(travels).
    result = VALUE #( FOR travel IN travels ( %tky = travel-%tky %param = travel ) ).
  ENDMETHOD.

  METHOD reject.
    MODIFY ENTITIES OF zi_travel_jls IN LOCAL MODE
      ENTITY Travel
        UPDATE
          FIELDS ( overall_status )
          WITH VALUE #( FOR key IN keys ( %tky = key-%tky  overall_status = 'X' ) ).

    READ ENTITIES OF zi_travel_jls IN LOCAL MODE
      ENTITY Travel
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(travels).
    result = VALUE #( FOR travel IN travels ( %tky = travel-%tky %param = travel ) ).
  ENDMETHOD.
ENDCLASS.
