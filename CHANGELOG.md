## 0.0.7

BUG FIXES:

* `LogAccess` and `ServiceomatBase` now also list the ARN of the service's own log group without a trailing `:*`. An AWS Health notice says that from 2027-04-26 group-level actions such as `logs:DescribeLogStreams` need that form. Upgrade before then, or expect `logs:DescribeLogStreams` on that group to be denied. The `:*` ARN stays, for stream-level actions such as `logs:CreateLogStream`.

## 0.0.6

ENHANCEMENTS:

* Allows aws provider 6.x.

## 0.0.5

ENHANCEMENTS:

* Adds support for an interservice communication bucket.

## 0.0.4

ENHANCEMENTS:

* Create a new ServiceomatBase policy which combines LogAccess and ConfigAccess, to reduce role policy attachements.

BUG FIXES:

* Now respects the log_access_policy_name and config_access_policy_name inputs.

## 0.0.3

BUG FIXES:

* Fix reading organization prefix parameter.

## 0.0.2

BUG FIXES:

* Fix error when the `tags` variable is unset.

## 0.0.1

Initial release
