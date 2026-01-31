-- Insert sample users
INSERT INTO users (name, role) VALUES 
  ('אמא', 'mom'),
  ('דני', 'family'),
  ('שרה', 'family'),
  ('יוסי', 'family')
ON CONFLICT DO NOTHING;

-- Insert sample tasks
INSERT INTO tasks (title, description, assigned_to, completed) VALUES 
  ('לנקות את המטבח', 'לשטוף כלים ולנגב משטחים', 2, false),
  ('לפנות אשפה', 'לקחת את האשפה לפח בחוץ', 3, false),
  ('לסדר את החדר', 'לאסוף בגדים ולסדר מיטה', 4, true),
  ('לשאוב אבק בסלון', 'לשאוב את כל הסלון כולל מתחת לספה', 2, false),
  ('להכין שיעורי בית', 'לסיים מתמטיקה ואנגלית', 4, false);
