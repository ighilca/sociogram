-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Create roles lookup table
CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Create departments lookup table
CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Create team_members table with FK references
CREATE TABLE team_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    label TEXT NOT NULL,
    role_id UUID REFERENCES roles(id) NOT NULL,
    department_id UUID REFERENCES departments(id) NOT NULL,
    email TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Email uniqueness and validation
CREATE UNIQUE INDEX idx_team_members_email ON team_members(email) WHERE email IS NOT NULL;
ALTER TABLE team_members ADD CONSTRAINT valid_email
    CHECK (email IS NULL OR email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

-- Create collaborations table
CREATE TABLE collaborations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source UUID REFERENCES team_members(id) ON DELETE CASCADE NOT NULL,
    target UUID REFERENCES team_members(id) ON DELETE CASCADE NOT NULL,
    score INTEGER NOT NULL CHECK (score >= 0 AND score <= 4),
    direction TEXT NOT NULL CHECK (direction IN ('outgoing', 'incoming')),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    CONSTRAINT different_members CHECK (source != target)
);

-- Indexes
CREATE INDEX idx_collaborations_source ON collaborations(source);
CREATE INDEX idx_collaborations_target ON collaborations(target);
CREATE INDEX idx_collaborations_timestamp ON collaborations(timestamp);

-- View for average collaboration scores
CREATE VIEW collaboration_scores AS
SELECT
    m.id,
    m.label,
    r.name AS role,
    d.name AS department,
    COALESCE(AVG(c.score)::NUMERIC(10,2), 0) AS avg_score,
    COUNT(c.id) AS total_collaborations
FROM team_members m
JOIN roles r ON r.id = m.role_id
JOIN departments d ON d.id = m.department_id
LEFT JOIN collaborations c ON (m.id = c.source OR m.id = c.target)
GROUP BY m.id, m.label, r.name, d.name;

-- Users table for auth management
CREATE TABLE IF NOT EXISTS public.users (
    id UUID REFERENCES auth.users ON DELETE CASCADE,
    email TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    last_sign_in_at TIMESTAMP WITH TIME ZONE,
    disabled BOOLEAN DEFAULT false,
    PRIMARY KEY (id)
);

-- Enable RLS on users
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own user data" ON users FOR SELECT
    USING (auth.uid() = id);

-- Trigger to create public.users entry on auth signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
BEGIN
    INSERT INTO public.users (id, email, created_at)
    VALUES (new.id, new.email, new.created_at);
    RETURN new;
END;
$$;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- Admin users view
CREATE OR REPLACE VIEW public.admin_users AS
SELECT
    au.id,
    au.email,
    au.created_at,
    au.last_sign_in_at,
    NOT COALESCE(u.disabled, false) AS is_active,
    au.role AS user_role,
    au.raw_user_meta_data
FROM auth.users au
LEFT JOIN public.users u ON u.id = au.id
ORDER BY au.created_at DESC;

-- RLS policies for all tables
ALTER TABLE team_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE collaborations ENABLE ROW LEVEL SECURITY;
ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE departments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow authenticated read access" ON team_members FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow authenticated insert access" ON team_members FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Allow authenticated update access" ON team_members FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Allow authenticated delete access" ON team_members FOR DELETE TO authenticated USING (true);

CREATE POLICY "Allow authenticated read access" ON collaborations FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow authenticated insert access" ON collaborations FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Allow authenticated update access" ON collaborations FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Allow authenticated delete access" ON collaborations FOR DELETE TO authenticated USING (true);

CREATE POLICY "Allow authenticated read access" ON roles FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow authenticated insert access" ON roles FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Allow authenticated read access" ON departments FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow authenticated insert access" ON departments FOR INSERT TO authenticated WITH CHECK (true);

-- Allow anon access too for the API to work with anon key
CREATE POLICY "Allow anon read access" ON team_members FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon insert access" ON team_members FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "Allow anon update access" ON team_members FOR UPDATE TO anon USING (true);
CREATE POLICY "Allow anon delete access" ON team_members FOR DELETE TO anon USING (true);

CREATE POLICY "Allow anon read access" ON collaborations FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon insert access" ON collaborations FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "Allow anon update access" ON collaborations FOR UPDATE TO anon USING (true);
CREATE POLICY "Allow anon delete access" ON collaborations FOR DELETE TO anon USING (true);

CREATE POLICY "Allow anon read access" ON roles FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon read access" ON departments FOR SELECT TO anon USING (true);
