-- 1. Group hosts by hardware info
-- Group hosts by CPU number and sort by memory size in descending order
-- within each cpu_number group.
SELECT 
  cpu_number, 
  id, 
  total_mem 
FROM 
  host_info 
ORDER BY 
  cpu_number, 
  total_mem DESC;
-- 2. Average memory usage
-- Average used memory (%) over 5-minute intervals for each host.
SELECT 
  i.id AS host_id, 
  i.hostname, 
  date_trunc('hour', s.timestamp) + date_part('minute', s.timestamp):: int / 5 * interval '5 minute' AS interval_start, 
  ROUND(
    AVG(
      (
        i.total_mem / 1024.0 - s.memory_free
      ) / (i.total_mem / 1024.0) * 100
    ), 
    2
  ) AS avg_used_mem_percentage 
FROM 
  host_usage s 
  JOIN host_info i ON i.id = s.host_id 
GROUP BY 
  i.id, 
  i.hostname, 
  interval_start 
ORDER BY 
  i.id, 
  interval_start;
-- 3. Detect host failure
-- A host is considered failed when it inserts fewer than 3 data points
-- within a 5-minute interval.
SELECT 
  host_id, 
  date_trunc('hour', timestamp) + date_part('minute', timestamp):: int / 5 * interval '5 minute' AS ts, 
  COUNT(*) AS num_data_points 
FROM 
  host_usage 
GROUP BY 
  host_id, 
  ts 
HAVING 
  COUNT(*) < 3 
ORDER BY 
  host_id, 
  ts;
