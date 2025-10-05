-- Total Impressions (by Campaign)

SELECT campaign_id, COUNT(*) AS total_impressions
FROM campaign_events
GROUP BY campaign_id;

--  Click-Through Rate (CTR) 


SELECT campaign_id,
       SUM(CASE WHEN click_time 
          IS NOT NULL THEN 1 ELSE 0 END)
           / COUNT(*) * 100 AS ctr_percent
FROM campaign_events
GROUP BY campaign_id;

--  Viewable Impression Rate 

SELECT campaign_id,
       SUM(CASE WHEN viewable_impression 
         = TRUE THEN 1 ELSE 0 END) / COUNT(*)
           * 100 AS viewable_impression_rate
FROM campaign_events
GROUP BY campaign_id;

--  Conversion Rate (CVR) 

SELECT ce.campaign_id,
       COUNT(DISTINCT conv.conversion_id) 
       / COUNT(DISTINCT ce.event_id) * 100 AS conversion_rate
FROM campaign_events ce
LEFT JOIN conversions conv ON ce.impression_id = conv.impression_id
GROUP BY ce.campaign_id;

--  Audience Reach (unique members per campaign) 

SELECT campaign_id,
       COUNT(DISTINCT hashed_member_id) AS unique_members_reached
FROM campaign_events
GROUP BY campaign_id;

--  Premier Member Engagement Rate

SELECT ce.campaign_id,
       SUM(CASE WHEN mm.premier_status IN 
         ('Silver','Gold','Platinum','1K') 
          THEN 1 ELSE 0 END) / COUNT(*) * 100 
           AS premier_engagement_rate
FROM campaign_events ce
JOIN mileageplus_members mm ON ce.hashed_member_id = mm.hashed_member_id
GROUP BY ce.campaign_id;

--  Average Onboard Spend by Exposed Audience 

SELECT ce.campaign_id,
       AVG(mm.onboard_spend_avg) AS avg_onboard_spend
FROM campaign_events ce
JOIN mileageplus_members mm ON ce.hashed_member_id = mm.hashed_member_id
GROUP BY ce.campaign_id;


--  Upgrade Success vs Campaign Engagement (CTR correlation prep) 

SELECT ce.campaign_id,
       AVG(pp.upgrade_success_rate) AS avg_upgrade_success_rate,
       SUM(CASE WHEN ce.click_time IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*) * 100 AS ctr_percent
FROM campaign_events ce
JOIN passenger_profiles pp ON ce.hashed_member_id = pp.hashed_member_id
GROUP BY ce.campaign_id;

--  Top Routes by Ad Engagement 

SELECT p.route,
       SUM(CASE WHEN ce.click_time IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*) * 100 AS route_ctr
FROM campaign_events ce
JOIN placements p ON ce.placement_id = p.placement_id
GROUP BY p.route
ORDER BY route_ctr DESC;


-- Clean Room Overlap % by Campaign 

SELECT c.campaign_id,
       cr.partner_name,
       AVG(cr.overlap_percentage) AS avg_overlap_percentage
FROM clean_room_data cr
JOIN campaign_events ce ON cr.hashed_member_id = ce.hashed_member_id
JOIN campaigns c ON ce.campaign_id = c.campaign_id
GROUP BY c.campaign_id, cr.partner_name;

--  Attributed Revenue (ROAS) 

SELECT ce.campaign_id,
       SUM(conv.conversion_value) / SUM(ce.cost) AS roas
FROM campaign_events ce
JOIN conversions conv ON ce.impression_id = conv.impression_id
GROUP BY ce.campaign_id;
 
 
 --  Cross-Device Attribution Rate 
 
 SELECT ce.campaign_id,
       COUNT(DISTINCT CASE WHEN p.device_type = 'Seatback_Screen' THEN conv.conversion_id END) /
       COUNT(DISTINCT conv.conversion_id) * 100 AS cross_device_attribution_rate
FROM campaign_events ce
JOIN conversions conv ON ce.impression_id = conv.impression_id
JOIN placements p ON ce.placement_id = p.placement_id
GROUP BY ce.campaign_id;

--  High-Value Audience Index (example)

SELECT ce.campaign_id,
       SUM(CASE 
           WHEN mm.premier_status IN ('Platinum','1K') THEN 2
           WHEN mm.premier_status = 'Gold' THEN 1
           ELSE 0 END 
           + CASE 
             WHEN pp.modeled_income >= 200000 THEN 2
             WHEN pp.modeled_income >= 100000 THEN 1
             ELSE 0 END
       ) AS high_value_index
FROM campaign_events ce
JOIN mileageplus_members mm ON ce.hashed_member_id = mm.hashed_member_id
JOIN passenger_profiles pp ON ce.hashed_member_id = pp.hashed_member_id
GROUP BY ce.campaign_id;

--  Campaign ROI by Audience Segment

SELECT pp.traveler_type,
       ce.campaign_id,
       SUM(conv.conversion_value) / SUM(ce.cost) AS roi
FROM campaign_events ce
JOIN conversions conv ON ce.impression_id = conv.impression_id
JOIN passenger_profiles pp ON ce.hashed_member_id = pp.hashed_member_id
GROUP BY pp.traveler_type, ce.campaign_id;

