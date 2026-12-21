/// Front Desk Models - Main Export
library;

// Auth & Building
export 'auth_models.dart'
    show
        FrontDeskAuthUser,
        OtpSendRequest,
        OtpVerifyRequest,
        OtpVerifyResponse,
        BuildingLogin,
        BuildingDetails;

// Room Inventory
export 'room_inventory_models.dart'
    show
        HotelFloorItem,
        RoomCategoryResponse,
        RoomResponse,
        PricingPlanResponse;

// Guest
export 'guest_models.dart' show GuestDocument, HotelGuest, GuestCreateRequest;

// Reservations
export 'reservation_models.dart'
    show
        ReservationSource,
        ReservationStatus,
        HotelReservationRoom,
        HotelFolioItem,
        HotelPayment,
        HotelFolio,
        HotelReservation,
        ReservationListResponse,
        BaseReservationCreate,
        WalkInReservationCreate,
        PhoneReservationCreate,
        WebsiteReservationCreate,
        OtaReservationCreate,
        CorporateReservationCreate,
        TravelAgentReservationCreate,
        GroupReservationCreate,
        RepeatGuestReservationCreate,
        CheckInRequest,
        CheckInIdDocument,
        RoomTransferRequest,
        StayExtensionRequest,
        RestaurantRoomPostingRequest,
        CheckoutSettlementRequest,
        HotelCorporate,
        CorporateCreateRequest;

// Operations
export 'operations_models.dart'
    show
        HousekeepingTask,
        HousekeepingTaskCreateRequest,
        HousekeepingStatusUpdateRequest,
        RoomServiceOrder,
        RoomServiceOrderCreateRequest,
        RoomServiceStatusUpdateRequest,
        MaintenanceTicket,
        MaintenanceTicketCreateRequest,
        MaintenanceStatusUpdateRequest,
        StaffAssignRequest;

// WebSocket (disabled - requires web_socket_channel package)
// export 'websocket_models.dart' show
//     FrontDeskWsEvent,
//     WsRoomStatusUpdate,
//     WsRoomServiceUpdate,
//     WsMaintenanceUpdate,
//     WsEvent,
//     FrontDeskWebSocketService;
