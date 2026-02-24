-- Seed roles
INSERT INTO roles (name) VALUES
    ('Développeur'),
    ('Designer'),
    ('Manager'),
    ('Chef de projet'),
    ('Analyste');

-- Seed departments
INSERT INTO departments (name) VALUES
    ('Engineering'),
    ('Design'),
    ('Management'),
    ('Marketing'),
    ('Produit');

-- Seed team members
DO $$
DECLARE
    dev_role_id UUID;
    design_role_id UUID;
    manager_role_id UUID;
    eng_dept_id UUID;
    design_dept_id UUID;
    mgmt_dept_id UUID;
    member1_id UUID;
    member2_id UUID;
    member3_id UUID;
    member4_id UUID;
    member5_id UUID;
BEGIN
    SELECT id INTO dev_role_id FROM roles WHERE name = 'Développeur';
    SELECT id INTO design_role_id FROM roles WHERE name = 'Designer';
    SELECT id INTO manager_role_id FROM roles WHERE name = 'Manager';
    SELECT id INTO eng_dept_id FROM departments WHERE name = 'Engineering';
    SELECT id INTO design_dept_id FROM departments WHERE name = 'Design';
    SELECT id INTO mgmt_dept_id FROM departments WHERE name = 'Management';

    member1_id := uuid_generate_v4();
    member2_id := uuid_generate_v4();
    member3_id := uuid_generate_v4();
    member4_id := uuid_generate_v4();
    member5_id := uuid_generate_v4();

    INSERT INTO team_members (id, label, role_id, department_id) VALUES
        (member1_id, 'Alice Martin', dev_role_id, eng_dept_id),
        (member2_id, 'Bob Dupont', design_role_id, design_dept_id),
        (member3_id, 'Claire Bernard', manager_role_id, mgmt_dept_id),
        (member4_id, 'David Leroy', dev_role_id, eng_dept_id),
        (member5_id, 'Emma Petit', design_role_id, design_dept_id);

    INSERT INTO collaborations (source, target, score, direction) VALUES
        (member1_id, member2_id, 3, 'outgoing'),
        (member2_id, member3_id, 4, 'outgoing'),
        (member3_id, member1_id, 2, 'outgoing'),
        (member1_id, member4_id, 4, 'outgoing'),
        (member4_id, member5_id, 3, 'outgoing'),
        (member5_id, member3_id, 2, 'outgoing'),
        (member2_id, member4_id, 3, 'outgoing');
END $$;
