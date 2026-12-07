xquery version '1.0-ml';

import module namespace test = 'http://marklogic.com/test' at '/test/test-helper.xqy';
import module namespace search = "http://marklogic.com/appservices/search" at "/MarkLogic/appservices/search/search.xqy";
import module namespace search-test = "https://caselaw.nationalarchives.gov.uk/test/search" at "/test/lib/search-test-helper.xqy";

declare function local:editor-search($order as xs:string) {
  search-test:search(
    map:entry("q", "orderfixture") => map:with("order", $order)
  )
};

declare function local:public-search($order as xs:string) {
  search-test:search-as-public-ui(
    map:entry("q", "orderfixture") => map:with("order", $order)
  )
};

let $editor-ascending := local:editor-search("date")
let $editor-descending := local:editor-search("-date")
let $public-ascending := local:public-search("date")
let $public-descending := local:public-search("-date")

let $editor-ascending-uris := for $result in $editor-ascending//search:result return string($result/@uri)

let $editor-descending-uris := for $result in $editor-descending//search:result return string($result/@uri)

(: Ignore the undated document when checking the relative decision-date order. MarkLogic may place missing sort values at either end of the results. :)
let $editor-ascending-dated-uris := $editor-ascending-uris[. ne "/order/undated.xml"]

let $editor-descending-dated-uris := $editor-descending-uris[. ne "/order/undated.xml"]

let $public-ascending-uris := for $result in $public-ascending//search:result return string($result/@uri)

let $public-descending-uris := for $result in $public-descending//search:result return string($result/@uri)

return (
  (: Editor searches retain undated documents. :)
  test:assert-equal("4", string($editor-ascending//@total)),
  test:assert-equal(1, count($editor-ascending//search:result[@uri = "/order/undated.xml"])),
  test:assert-equal("/order/oldest.xml", $editor-ascending-dated-uris[1]),
  test:assert-equal("/order/middle.xml", $editor-ascending-dated-uris[2]),
  test:assert-equal("/order/newest.xml", $editor-ascending-dated-uris[3]),

  test:assert-equal("4", string($editor-descending//@total)),
  test:assert-equal(1, count($editor-descending//search:result[@uri = "/order/undated.xml"])),
  test:assert-equal("/order/newest.xml", $editor-descending-dated-uris[1]),
  test:assert-equal("/order/middle.xml", $editor-descending-dated-uris[2]),
  test:assert-equal("/order/oldest.xml", $editor-descending-dated-uris[3]),

  (: Public searches preserve the existing published-only behaviour. :)
  test:assert-equal("3", string($public-ascending//@total)),
  test:assert-equal(0, count($public-ascending//search:result[@uri = "/order/undated.xml"])),
  test:assert-equal("/order/oldest.xml", $public-ascending-uris[1]),
  test:assert-equal("/order/middle.xml", $public-ascending-uris[2]),
  test:assert-equal("/order/newest.xml", $public-ascending-uris[3]),

  test:assert-equal("3", string($public-descending//@total)),
  test:assert-equal(0, count($public-descending//search:result[@uri = "/order/undated.xml"])),
  test:assert-equal("/order/newest.xml", $public-descending-uris[1]),
  test:assert-equal("/order/middle.xml", $public-descending-uris[2]),
  test:assert-equal("/order/oldest.xml", $public-descending-uris[3])
)
