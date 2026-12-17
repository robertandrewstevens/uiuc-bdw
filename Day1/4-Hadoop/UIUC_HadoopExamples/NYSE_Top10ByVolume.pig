-- TOP 10 stocks by volume
a = LOAD 'NYSE-2000-2001.tsv' USING PigStorage('\t') AS (exchange:chararray, stock_symbol:chararray, date:chararray, stock_price_open:double, stock_price_high:double, stock_price_low:double, stock_price_close:double, stock_volume:double, stock_price_adj_close:double);
c = group a by stock_symbol;
d = foreach c generate group as symbol, AVG(a.stock_volume) as avg_vol;
e = ORDER d by avg_vol DESC;
f = limit e 10;
dump f;


