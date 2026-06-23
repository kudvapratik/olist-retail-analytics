-- service account for dbt 

use role useradmin;

create user if not exists dbt_svc_user
    rsa_public_key = '<YOUR_RSA_PUBLIC_KEY>'
    default_role = dbt_role
    default_warehouse = dbt_wh
    default_namespace = 'retail_dw.staging'
    comment = 'service account dbt runs as - key pair auth, no password';

use role securityadmin;
grant role dbt_role to user dbt_svc_user;

-- verify the key landed - rsa_public_key_fp should show a fingerprint, not null
desc user dbt_svc_user;
