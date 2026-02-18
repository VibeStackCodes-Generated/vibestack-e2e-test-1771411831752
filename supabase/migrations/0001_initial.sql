CREATE TYPE case_material AS ENUM ('steel', 'gold', 'platinum', 'titanium');

CREATE TYPE movement_type AS ENUM ('automatic', 'manual', 'quartz');

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS "collections" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "name" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "description" TEXT,
  "sort_order" INTEGER NOT NULL DEFAULT 0,
  "is_featured" BOOLEAN NOT NULL DEFAULT false
);

CREATE TRIGGER trg_collections_updated_at BEFORE UPDATE ON "collections" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "watches" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "name" TEXT NOT NULL,
  "brand" TEXT NOT NULL,
  "reference_number" TEXT NOT NULL,
  "case_material" TEXT NOT NULL,
  "movement_type" TEXT NOT NULL,
  "water_resistance_m" INTEGER,
  "price_usd" NUMERIC NOT NULL,
  "description" TEXT,
  "is_active" BOOLEAN NOT NULL DEFAULT true,
  "sort_order" INTEGER NOT NULL DEFAULT 0
);

CREATE TRIGGER trg_watches_updated_at BEFORE UPDATE ON "watches" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "collection_watches" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "collection_id" UUID NOT NULL,
  "watch_id" UUID NOT NULL,
  "position" INTEGER NOT NULL DEFAULT 0
);

CREATE TRIGGER trg_collection_watches_updated_at BEFORE UPDATE ON "collection_watches" FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for watches

CREATE OR REPLACE FUNCTION get_watches_stats()
RETURNS TABLE(total_count bigint, avg_price_usd numeric, sum_price_usd numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(price_usd)::numeric,
    sum(price_usd)::numeric
  FROM public.watches;
$$;