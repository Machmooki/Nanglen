insert into public.review_tags (slug, label_th, label_en, tag_group, sort_order) values
    ('pet_friendly', 'เหมาะกับพาสัตว์เลี้ยง', 'Pet-friendly', 'activity', 25)
on conflict (slug) do update
    set label_th = excluded.label_th,
        label_en = excluded.label_en,
        tag_group = excluded.tag_group,
        sort_order = excluded.sort_order,
        is_active = true;
