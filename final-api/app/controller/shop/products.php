<?php
declare(strict_types=1);

require_once __DIR__ . '/../../common/api.php';
require_once __DIR__ . '/../../common/db.php';
require_once __DIR__ . '/../common.php';
require_once __DIR__ . '/../../model/product.php';

class ShopProductController
{
    private ProductModel $model;

    public function __construct(ProductModel $model)
    {
        $this->model = $model;
    }

    public function index(array $query): void
    {
        $keyword = search_keyword($query);
        $pagination = pagination_params_10_20($query);
        $rawCategoryId = $query['category_id'] ?? '';
        $categoryId = $rawCategoryId === '' ? null : positive_integer($rawCategoryId, 'category_id');

        json_response(true, 'Đã tải danh sách sản phẩm.', $this->model->searchPublic($keyword, $categoryId, $pagination));
    }
}

if (realpath($_SERVER['SCRIPT_FILENAME'] ?? '') === realpath(__FILE__)) {
    api_init();
    require_method(['GET']);
    // No15 is public. Authentication is required later for cart/checkout, not browsing.
    $controller = new ShopProductController(new ProductModel(db()));
    $controller->index($_GET);
}
