-- Occupation des tablespaces permanents, en tenant compte de l'autoextend
set lines 200 pages 100
col tablespace_name for a30
select df.tablespace_name,
       round(df.alloue_mo)                                  alloue_mo,
       round(df.max_mo)                                     max_mo,
       round(df.alloue_mo - nvl(fs.libre_mo, 0))            utilise_mo,
       round(100 * (df.alloue_mo - nvl(fs.libre_mo, 0)) / df.max_mo, 1) pct_utilise_max
from  (select tablespace_name,
              sum(bytes) / 1048576                                         alloue_mo,
              sum(greatest(bytes, decode(autoextensible, 'YES', maxbytes, bytes))) / 1048576 max_mo
       from dba_data_files group by tablespace_name) df
left join (select tablespace_name, sum(bytes) / 1048576 libre_mo
           from dba_free_space group by tablespace_name) fs
  on fs.tablespace_name = df.tablespace_name
order by pct_utilise_max desc;
