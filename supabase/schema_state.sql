-- ============================================================================
-- Повний експорт метаданих схеми public у форматі єдиного JSON-об'єкта
-- Призначення: передача структури БД Supabase у контекст ШІ (Claude тощо)
-- ============================================================================

[
  {
    "columns": [
      {
        "table_name": "ad_spend",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "ad_spend",
        "column_name": "month",
        "data_type": "date",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "ad_spend",
        "column_name": "channel",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "ad_spend",
        "column_name": "amount_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "ad_spend",
        "column_name": "note",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "ad_spend",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "appointments",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "appointments",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "car_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "lead_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "kind",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'inspection'::text"
      },
      {
        "table_name": "appointments",
        "column_name": "starts_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "duration_min",
        "data_type": "integer",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "assignee",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "status",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'planned'::text"
      },
      {
        "table_name": "appointments",
        "column_name": "notes",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "appointments",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "bonus_moves",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "kind",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "amount_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "order_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "expires_at",
        "data_type": "date",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "note",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "created_by",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "bonus_moves",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "cars",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "cars",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "brand",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "model",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "car_class",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "color",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "plate",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "year",
        "data_type": "integer",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "cars",
        "column_name": "notes",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "clients",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "phone",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "telegram",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "viber",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "whatsapp",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "instagram",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "email",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "source",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "utm_source",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "utm_medium",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "utm_campaign",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "consent_processing",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "false"
      },
      {
        "table_name": "clients",
        "column_name": "consent_processing_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "consent_marketing",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "false"
      },
      {
        "table_name": "clients",
        "column_name": "consent_marketing_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "consent_version",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "notes",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "clients",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "clients",
        "column_name": "referred_by",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "conversations",
        "column_name": "channel",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "external_id",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "display_name",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "username",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "business_connection_id",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "last_text",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "conversations",
        "column_name": "last_message_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "conversations",
        "column_name": "unread",
        "data_type": "integer",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "conversations",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "integration_tokens",
        "column_name": "channel",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "integration_tokens",
        "column_name": "account_id",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "integration_tokens",
        "column_name": "token",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "integration_tokens",
        "column_name": "expires_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "integration_tokens",
        "column_name": "updated_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "leads",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "leads",
        "column_name": "lead_id_site",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "contact_method",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "contact",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "service_interest",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "status",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'new'::text"
      },
      {
        "table_name": "leads",
        "column_name": "lost_reason",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "assignee",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "first_response_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "next_contact_at",
        "data_type": "date",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "utm_source",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "utm_medium",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "utm_campaign",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "utm_content",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "utm_term",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "landing_page",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "referrer",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "consent_processing",
        "data_type": "boolean",
        "is_nullable": "YES",
        "column_default": "false"
      },
      {
        "table_name": "leads",
        "column_name": "consent_marketing",
        "data_type": "boolean",
        "is_nullable": "YES",
        "column_default": "false"
      },
      {
        "table_name": "leads",
        "column_name": "consent_version",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "car",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "car_class",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "preferred_time",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "comment",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "leads",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "leads",
        "column_name": "alert_level",
        "data_type": "integer",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "leads",
        "column_name": "tg_message_id",
        "data_type": "bigint",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "id",
        "data_type": "integer",
        "is_nullable": "NO",
        "column_default": "1"
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "cashback_percent",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "bonus_valid_days",
        "data_type": "integer",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "max_pay_share_percent",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "100"
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "referral_referrer_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "referral_referred_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "referral_min_order_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "loyalty_settings",
        "column_name": "referral_max_per_referrer",
        "data_type": "integer",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "materials",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "materials",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "materials",
        "column_name": "unit",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "materials",
        "column_name": "min_stock",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "materials",
        "column_name": "active",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "true"
      },
      {
        "table_name": "materials",
        "column_name": "note",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "messages",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "messages",
        "column_name": "conversation_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "messages",
        "column_name": "direction",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "messages",
        "column_name": "text",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "messages",
        "column_name": "ext_msg_id",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "messages",
        "column_name": "sent_by",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "messages",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "order_items",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "order_items",
        "column_name": "order_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "service_id",
        "data_type": "bigint",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "price",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "currency",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'UAH'::text"
      },
      {
        "table_name": "order_items",
        "column_name": "qty",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "1"
      },
      {
        "table_name": "order_items",
        "column_name": "remind_at",
        "data_type": "date",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "revenue_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "materials_cost_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "order_items",
        "column_name": "labor_cost_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "order_photos",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "order_photos",
        "column_name": "order_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "order_photos",
        "column_name": "kind",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "order_photos",
        "column_name": "path",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "order_photos",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "orders",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "orders",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "car_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "appointment_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "status",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'accepted'::text"
      },
      {
        "table_name": "orders",
        "column_name": "discount_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "orders",
        "column_name": "usd_rate",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "payment_method",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "paid_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "paid_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "intake_notes",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "delivery_notes",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "delivered_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "orders",
        "column_name": "share_status",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "false"
      },
      {
        "table_name": "orders",
        "column_name": "public_token",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "replace((gen_random_uuid())::text, '-'::text, ''::text)"
      },
      {
        "table_name": "orders",
        "column_name": "material_factor",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "1"
      },
      {
        "table_name": "orders",
        "column_name": "stock_deducted",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "false"
      },
      {
        "table_name": "orders",
        "column_name": "materials_cost_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "total_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "labor_cost_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "orders",
        "column_name": "bonus_used_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "orders",
        "column_name": "bonus_accrued_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "service_norms",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "service_norms",
        "column_name": "service_id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "service_norms",
        "column_name": "material_id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "service_norms",
        "column_name": "qty",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "category",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "price_from",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "currency",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'UAH'::text"
      },
      {
        "table_name": "services",
        "column_name": "price_text",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "duration_text",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "return_interval_days",
        "data_type": "integer",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "services",
        "column_name": "active",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "true"
      },
      {
        "table_name": "services",
        "column_name": "sort",
        "data_type": "integer",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "services",
        "column_name": "work_minutes",
        "data_type": "integer",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "settings",
        "column_name": "id",
        "data_type": "integer",
        "is_nullable": "NO",
        "column_default": "1"
      },
      {
        "table_name": "settings",
        "column_name": "hourly_cost_uah",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": "0"
      },
      {
        "table_name": "staff",
        "column_name": "user_id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "staff",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "staff",
        "column_name": "role",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": "'owner'::text"
      },
      {
        "table_name": "stock_moves",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "material_id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "kind",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "qty",
        "data_type": "numeric",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "unit_cost_uah",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "order_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "note",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "created_by",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "stock_moves",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "tg_connections",
        "column_name": "id",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "tg_connections",
        "column_name": "user_id",
        "data_type": "bigint",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "tg_connections",
        "column_name": "can_reply",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "true"
      },
      {
        "table_name": "tg_connections",
        "column_name": "is_enabled",
        "data_type": "boolean",
        "is_nullable": "NO",
        "column_default": "true"
      },
      {
        "table_name": "timeline",
        "column_name": "id",
        "data_type": "uuid",
        "is_nullable": "NO",
        "column_default": "gen_random_uuid()"
      },
      {
        "table_name": "timeline",
        "column_name": "client_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "timeline",
        "column_name": "lead_id",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "timeline",
        "column_name": "kind",
        "data_type": "text",
        "is_nullable": "NO",
        "column_default": null
      },
      {
        "table_name": "timeline",
        "column_name": "text",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "timeline",
        "column_name": "created_by",
        "data_type": "uuid",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "timeline",
        "column_name": "created_at",
        "data_type": "timestamp with time zone",
        "is_nullable": "NO",
        "column_default": "now()"
      },
      {
        "table_name": "v_stock",
        "column_name": "id",
        "data_type": "bigint",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "v_stock",
        "column_name": "name",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "v_stock",
        "column_name": "unit",
        "data_type": "text",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "v_stock",
        "column_name": "min_stock",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "v_stock",
        "column_name": "active",
        "data_type": "boolean",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "v_stock",
        "column_name": "balance",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      },
      {
        "table_name": "v_stock",
        "column_name": "avg_cost",
        "data_type": "numeric",
        "is_nullable": "YES",
        "column_default": null
      }
    ],
    "constraints": [
      {
        "table_name": "ad_spend",
        "constraint_name": "ad_spend_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "ad_spend",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "appointments",
        "constraint_name": "appointments_assignee_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "assignee",
        "foreign_table": "staff",
        "foreign_column": "user_id",
        "delete_rule": "NO ACTION",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "appointments",
        "constraint_name": "appointments_car_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "car_id",
        "foreign_table": "cars",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "appointments",
        "constraint_name": "appointments_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "appointments",
        "constraint_name": "appointments_lead_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "lead_id",
        "foreign_table": "leads",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "appointments",
        "constraint_name": "appointments_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "appointments",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "bonus_moves",
        "constraint_name": "bonus_moves_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "bonus_moves",
        "constraint_name": "bonus_moves_order_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "order_id",
        "foreign_table": "orders",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "bonus_moves",
        "constraint_name": "bonus_moves_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "bonus_moves",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "cars",
        "constraint_name": "cars_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "cars",
        "constraint_name": "cars_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "cars",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "clients",
        "constraint_name": "clients_referred_by_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "referred_by",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "clients",
        "constraint_name": "clients_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "clients",
        "constraint_name": "clients_phone_key",
        "constraint_type": "UNIQUE",
        "column_name": "phone",
        "foreign_table": "clients",
        "foreign_column": "phone",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "conversations",
        "constraint_name": "conversations_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "conversations",
        "constraint_name": "conversations_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "conversations",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "conversations",
        "constraint_name": "conversations_channel_external_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "channel",
        "foreign_table": "conversations",
        "foreign_column": "channel",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "conversations",
        "constraint_name": "conversations_channel_external_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "channel",
        "foreign_table": "conversations",
        "foreign_column": "external_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "conversations",
        "constraint_name": "conversations_channel_external_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "external_id",
        "foreign_table": "conversations",
        "foreign_column": "channel",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "conversations",
        "constraint_name": "conversations_channel_external_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "external_id",
        "foreign_table": "conversations",
        "foreign_column": "external_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "integration_tokens",
        "constraint_name": "integration_tokens_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "channel",
        "foreign_table": "integration_tokens",
        "foreign_column": "channel",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "leads",
        "constraint_name": "leads_assignee_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "assignee",
        "foreign_table": "staff",
        "foreign_column": "user_id",
        "delete_rule": "NO ACTION",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "leads",
        "constraint_name": "leads_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "leads",
        "constraint_name": "leads_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "leads",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "leads",
        "constraint_name": "leads_lead_id_site_key",
        "constraint_type": "UNIQUE",
        "column_name": "lead_id_site",
        "foreign_table": "leads",
        "foreign_column": "lead_id_site",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "loyalty_settings",
        "constraint_name": "loyalty_settings_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "loyalty_settings",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "materials",
        "constraint_name": "materials_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "materials",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "messages",
        "constraint_name": "messages_conversation_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "conversation_id",
        "foreign_table": "conversations",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "messages",
        "constraint_name": "messages_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "messages",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "messages",
        "constraint_name": "messages_conversation_id_ext_msg_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "ext_msg_id",
        "foreign_table": "messages",
        "foreign_column": "conversation_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "messages",
        "constraint_name": "messages_conversation_id_ext_msg_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "conversation_id",
        "foreign_table": "messages",
        "foreign_column": "conversation_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "messages",
        "constraint_name": "messages_conversation_id_ext_msg_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "conversation_id",
        "foreign_table": "messages",
        "foreign_column": "ext_msg_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "messages",
        "constraint_name": "messages_conversation_id_ext_msg_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "ext_msg_id",
        "foreign_table": "messages",
        "foreign_column": "ext_msg_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "order_items",
        "constraint_name": "order_items_order_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "order_id",
        "foreign_table": "orders",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "order_items",
        "constraint_name": "order_items_service_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "service_id",
        "foreign_table": "services",
        "foreign_column": "id",
        "delete_rule": "NO ACTION",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "order_items",
        "constraint_name": "order_items_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "order_items",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "order_photos",
        "constraint_name": "order_photos_order_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "order_id",
        "foreign_table": "orders",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "order_photos",
        "constraint_name": "order_photos_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "order_photos",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "orders",
        "constraint_name": "orders_appointment_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "appointment_id",
        "foreign_table": "appointments",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "orders",
        "constraint_name": "orders_car_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "car_id",
        "foreign_table": "cars",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "orders",
        "constraint_name": "orders_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "orders",
        "constraint_name": "orders_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "orders",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_material_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "material_id",
        "foreign_table": "materials",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_service_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "service_id",
        "foreign_table": "services",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "service_norms",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_service_id_material_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "material_id",
        "foreign_table": "service_norms",
        "foreign_column": "material_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_service_id_material_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "service_id",
        "foreign_table": "service_norms",
        "foreign_column": "material_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_service_id_material_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "service_id",
        "foreign_table": "service_norms",
        "foreign_column": "service_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "service_norms",
        "constraint_name": "service_norms_service_id_material_id_key",
        "constraint_type": "UNIQUE",
        "column_name": "material_id",
        "foreign_table": "service_norms",
        "foreign_column": "service_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "services",
        "constraint_name": "services_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "services",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "settings",
        "constraint_name": "settings_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "settings",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "staff",
        "constraint_name": "staff_user_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "user_id",
        "foreign_table": null,
        "foreign_column": null,
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "staff",
        "constraint_name": "staff_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "user_id",
        "foreign_table": "staff",
        "foreign_column": "user_id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "stock_moves",
        "constraint_name": "stock_moves_material_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "material_id",
        "foreign_table": "materials",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "stock_moves",
        "constraint_name": "stock_moves_order_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "order_id",
        "foreign_table": "orders",
        "foreign_column": "id",
        "delete_rule": "SET NULL",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "stock_moves",
        "constraint_name": "stock_moves_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "stock_moves",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "tg_connections",
        "constraint_name": "tg_connections_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "tg_connections",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      },
      {
        "table_name": "timeline",
        "constraint_name": "timeline_client_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "client_id",
        "foreign_table": "clients",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "timeline",
        "constraint_name": "timeline_lead_id_fkey",
        "constraint_type": "FOREIGN KEY",
        "column_name": "lead_id",
        "foreign_table": "leads",
        "foreign_column": "id",
        "delete_rule": "CASCADE",
        "update_rule": "NO ACTION"
      },
      {
        "table_name": "timeline",
        "constraint_name": "timeline_pkey",
        "constraint_type": "PRIMARY KEY",
        "column_name": "id",
        "foreign_table": "timeline",
        "foreign_column": "id",
        "delete_rule": null,
        "update_rule": null
      }
    ],
    "indexes": [
      {
        "tablename": "ad_spend",
        "indexname": "ad_spend_pkey",
        "indexdef": "CREATE UNIQUE INDEX ad_spend_pkey ON public.ad_spend USING btree (id)"
      },
      {
        "tablename": "appointments",
        "indexname": "appointments_pkey",
        "indexdef": "CREATE UNIQUE INDEX appointments_pkey ON public.appointments USING btree (id)"
      },
      {
        "tablename": "bonus_moves",
        "indexname": "bonus_moves_pkey",
        "indexdef": "CREATE UNIQUE INDEX bonus_moves_pkey ON public.bonus_moves USING btree (id)"
      },
      {
        "tablename": "cars",
        "indexname": "cars_pkey",
        "indexdef": "CREATE UNIQUE INDEX cars_pkey ON public.cars USING btree (id)"
      },
      {
        "tablename": "clients",
        "indexname": "clients_phone_key",
        "indexdef": "CREATE UNIQUE INDEX clients_phone_key ON public.clients USING btree (phone)"
      },
      {
        "tablename": "clients",
        "indexname": "clients_pkey",
        "indexdef": "CREATE UNIQUE INDEX clients_pkey ON public.clients USING btree (id)"
      },
      {
        "tablename": "conversations",
        "indexname": "conversations_channel_external_id_key",
        "indexdef": "CREATE UNIQUE INDEX conversations_channel_external_id_key ON public.conversations USING btree (channel, external_id)"
      },
      {
        "tablename": "conversations",
        "indexname": "conversations_pkey",
        "indexdef": "CREATE UNIQUE INDEX conversations_pkey ON public.conversations USING btree (id)"
      },
      {
        "tablename": "integration_tokens",
        "indexname": "integration_tokens_pkey",
        "indexdef": "CREATE UNIQUE INDEX integration_tokens_pkey ON public.integration_tokens USING btree (channel)"
      },
      {
        "tablename": "leads",
        "indexname": "leads_lead_id_site_key",
        "indexdef": "CREATE UNIQUE INDEX leads_lead_id_site_key ON public.leads USING btree (lead_id_site)"
      },
      {
        "tablename": "leads",
        "indexname": "leads_pkey",
        "indexdef": "CREATE UNIQUE INDEX leads_pkey ON public.leads USING btree (id)"
      },
      {
        "tablename": "loyalty_settings",
        "indexname": "loyalty_settings_pkey",
        "indexdef": "CREATE UNIQUE INDEX loyalty_settings_pkey ON public.loyalty_settings USING btree (id)"
      },
      {
        "tablename": "materials",
        "indexname": "materials_pkey",
        "indexdef": "CREATE UNIQUE INDEX materials_pkey ON public.materials USING btree (id)"
      },
      {
        "tablename": "messages",
        "indexname": "messages_conv_idx",
        "indexdef": "CREATE INDEX messages_conv_idx ON public.messages USING btree (conversation_id, created_at)"
      },
      {
        "tablename": "messages",
        "indexname": "messages_conversation_id_ext_msg_id_key",
        "indexdef": "CREATE UNIQUE INDEX messages_conversation_id_ext_msg_id_key ON public.messages USING btree (conversation_id, ext_msg_id)"
      },
      {
        "tablename": "messages",
        "indexname": "messages_pkey",
        "indexdef": "CREATE UNIQUE INDEX messages_pkey ON public.messages USING btree (id)"
      },
      {
        "tablename": "order_items",
        "indexname": "order_items_pkey",
        "indexdef": "CREATE UNIQUE INDEX order_items_pkey ON public.order_items USING btree (id)"
      },
      {
        "tablename": "order_photos",
        "indexname": "order_photos_pkey",
        "indexdef": "CREATE UNIQUE INDEX order_photos_pkey ON public.order_photos USING btree (id)"
      },
      {
        "tablename": "orders",
        "indexname": "orders_pkey",
        "indexdef": "CREATE UNIQUE INDEX orders_pkey ON public.orders USING btree (id)"
      },
      {
        "tablename": "orders",
        "indexname": "orders_public_token_idx",
        "indexdef": "CREATE UNIQUE INDEX orders_public_token_idx ON public.orders USING btree (public_token)"
      },
      {
        "tablename": "service_norms",
        "indexname": "service_norms_pkey",
        "indexdef": "CREATE UNIQUE INDEX service_norms_pkey ON public.service_norms USING btree (id)"
      },
      {
        "tablename": "service_norms",
        "indexname": "service_norms_service_id_material_id_key",
        "indexdef": "CREATE UNIQUE INDEX service_norms_service_id_material_id_key ON public.service_norms USING btree (service_id, material_id)"
      },
      {
        "tablename": "services",
        "indexname": "services_pkey",
        "indexdef": "CREATE UNIQUE INDEX services_pkey ON public.services USING btree (id)"
      },
      {
        "tablename": "settings",
        "indexname": "settings_pkey",
        "indexdef": "CREATE UNIQUE INDEX settings_pkey ON public.settings USING btree (id)"
      },
      {
        "tablename": "staff",
        "indexname": "staff_pkey",
        "indexdef": "CREATE UNIQUE INDEX staff_pkey ON public.staff USING btree (user_id)"
      },
      {
        "tablename": "stock_moves",
        "indexname": "stock_moves_pkey",
        "indexdef": "CREATE UNIQUE INDEX stock_moves_pkey ON public.stock_moves USING btree (id)"
      },
      {
        "tablename": "tg_connections",
        "indexname": "tg_connections_pkey",
        "indexdef": "CREATE UNIQUE INDEX tg_connections_pkey ON public.tg_connections USING btree (id)"
      },
      {
        "tablename": "timeline",
        "indexname": "timeline_pkey",
        "indexdef": "CREATE UNIQUE INDEX timeline_pkey ON public.timeline USING btree (id)"
      }
    ],
    "rls_tables": [
      {
        "tablename": "ad_spend",
        "rowsecurity": true
      },
      {
        "tablename": "appointments",
        "rowsecurity": true
      },
      {
        "tablename": "bonus_moves",
        "rowsecurity": true
      },
      {
        "tablename": "cars",
        "rowsecurity": true
      },
      {
        "tablename": "clients",
        "rowsecurity": true
      },
      {
        "tablename": "conversations",
        "rowsecurity": true
      },
      {
        "tablename": "integration_tokens",
        "rowsecurity": true
      },
      {
        "tablename": "leads",
        "rowsecurity": true
      },
      {
        "tablename": "loyalty_settings",
        "rowsecurity": true
      },
      {
        "tablename": "materials",
        "rowsecurity": true
      },
      {
        "tablename": "messages",
        "rowsecurity": true
      },
      {
        "tablename": "order_items",
        "rowsecurity": true
      },
      {
        "tablename": "order_photos",
        "rowsecurity": true
      },
      {
        "tablename": "orders",
        "rowsecurity": true
      },
      {
        "tablename": "service_norms",
        "rowsecurity": true
      },
      {
        "tablename": "services",
        "rowsecurity": true
      },
      {
        "tablename": "settings",
        "rowsecurity": true
      },
      {
        "tablename": "staff",
        "rowsecurity": true
      },
      {
        "tablename": "stock_moves",
        "rowsecurity": true
      },
      {
        "tablename": "tg_connections",
        "rowsecurity": true
      },
      {
        "tablename": "timeline",
        "rowsecurity": true
      }
    ],
    "policies": [
      {
        "schemaname": "public",
        "tablename": "ad_spend",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "appointments",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "bonus_moves",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "cars",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "clients",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "conversations",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "leads",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "loyalty_settings",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "materials",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "messages",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "order_items",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "order_photos",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "orders",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "service_norms",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "services",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "settings",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "staff",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "(auth.uid() = user_id)",
        "with_check": "(auth.uid() = user_id)"
      },
      {
        "schemaname": "public",
        "tablename": "stock_moves",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "tg_connections",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      },
      {
        "schemaname": "public",
        "tablename": "timeline",
        "policyname": "лише команда",
        "permissive": "PERMISSIVE",
        "roles": [
          "authenticated"
        ],
        "cmd": "ALL",
        "qual": "is_staff()",
        "with_check": "is_staff()"
      }
    ],
    "routines": [
      {
        "routine_name": "inbox_add_message",
        "data_type": "uuid",
        "routine_definition": "\ndeclare cid uuid; n int;\nbegin\n  insert into conversations (channel, external_id, display_name, username, business_connection_id, client_id)\n  values (p_channel, p_external_id, p_name, p_username, p_conn,\n    (select c.id from clients c where\n       (p_channel = 'telegram' and p_username is not null and lower(replace(coalesce(c.telegram, ''), '@', '')) = lower(p_username)) or\n       (p_channel = 'instagram' and p_username is not null and lower(regexp_replace(coalesce(c.instagram, ''), '^.*instagram\\.com/|[@/]', '', 'g')) = lower(p_username)) or\n       (p_channel = 'whatsapp' and regexp_replace(coalesce(c.phone, ''), '\\D', '', 'g') = p_external_id)\n     limit 1))\n  on conflict (channel, external_id) do update set display_name = coalesce(excluded.display_name, conversations.display_name),\n    username = coalesce(excluded.username, conversations.username), business_connection_id = coalesce(excluded.business_connection_id, conversations.business_connection_id)\n  returning id into cid;\n  insert into messages (conversation_id, direction, text, ext_msg_id, sent_by, created_at) values (cid, p_direction, p_text, p_ext_msg_id, p_sent_by, p_at)\n  on conflict (conversation_id, ext_msg_id) do nothing;\n  get diagnostics n = row_count;\n  if n = 1 then\n    update conversations set last_text = left(coalesce(p_text, ''), 200), last_message_at = p_at, unread = case when p_direction = 'out' then 0 else unread + 1 end where id = cid;\n  end if;\n  return cid;\nend "
      },
      {
        "routine_name": "is_staff",
        "data_type": "boolean",
        "routine_definition": " select exists (select 1 from staff where user_id = auth.uid()) "
      },
      {
        "routine_name": "on_lead_created",
        "data_type": "trigger",
        "routine_definition": " begin insert into timeline (lead_id, kind, text) values (new.id, 'lead', 'Заявку отримано з сайту'); return new; end "
      }
    ],
    "triggers": [
      {
        "table_name": "leads",
        "trigger_name": "lead_created",
        "action_timing": "AFTER",
        "event_manipulation": "INSERT",
        "action_statement": "EXECUTE FUNCTION on_lead_created()"
      }
    ],
    "views": [
      {
        "view_name": "v_stock",
        "view_definition": " SELECT m.id,\n    m.name,\n    m.unit,\n    m.min_stock,\n    m.active,\n    COALESCE(sum(s.qty), (0)::numeric) AS balance,\n    COALESCE((sum((s.qty * s.unit_cost_uah)) FILTER (WHERE (s.kind = 'in'::text)) / NULLIF(sum(s.qty) FILTER (WHERE (s.kind = 'in'::text)), (0)::numeric)), (0)::numeric) AS avg_cost\n   FROM (materials m\n     LEFT JOIN stock_moves s ON ((s.material_id = m.id)))\n  GROUP BY m.id;"
      }
    ]
  }
]