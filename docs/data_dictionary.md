Layer	Column	Type	Description	Derived from
silver	is_hot	boolean	Temperature > 30°C	temperature
silver	traffic_severity	int	Heavy=2, Detour=1, Clear=0	traffic_status
gold	delay_rate_pct	decimal	% of shipments delayed	AVG(logistics_delay)*100
