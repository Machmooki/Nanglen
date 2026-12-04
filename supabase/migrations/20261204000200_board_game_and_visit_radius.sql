insert into public.review_tags (slug, label_th, label_en, tag_group, sort_order) values
    ('board_game', 'มีบอร์ดเกม', 'Board games', 'activity', 27)
on conflict (slug) do update
    set label_th = excluded.label_th,
        label_en = excluded.label_en,
        tag_group = excluded.tag_group,
        sort_order = excluded.sort_order,
        is_active = true;

update private.app_settings
set value = to_jsonb(greatest((select count(*) from public.review_tags where is_active), 1)), updated_at = now()
where key in ('filter_max_tags', 'review_max_tags');

update private.app_settings
set value = '500', updated_at = now()
where key = 'visit_radius_m';
