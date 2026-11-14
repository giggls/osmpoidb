-- special data types for various osm poi objects
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'showertype') THEN
        CREATE TYPE showertype AS ENUM ('hot', 'cold', 'yes', 'no', 'untagged');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'picnictype') THEN
        CREATE TYPE picnictype AS ENUM ('covered', 'yes', 'no', 'untagged');
    END IF;
END
$$;
