<?php
declare(strict_types=1);

class ProductModel
{
    private PDO $db;

    public function __construct(PDO $db)
    {
        $this->db = $db;
    }

    /** Public catalog: hidden categories are excluded from every product query. */
    public function searchPublic(string $keyword, ?int $categoryId, array $pagination): array
    {
        $from = ' FROM products p INNER JOIN categories c ON c.id = p.category_id';
        $where = ' WHERE c.visible_flag = 1';
        $params = [];

        if ($keyword !== '') {
            $where .= " AND (p.name LIKE :name ESCAPE '!' OR p.description LIKE :description ESCAPE '!')";
            $params['name'] = escape_like($keyword);
            $params['description'] = $params['name'];
        }
        if ($categoryId !== null) {
            $where .= ' AND p.category_id = :category_id';
            $params['category_id'] = $categoryId;
        }

        $count = $this->db->prepare('SELECT COUNT(*)' . $from . $where);
        $count->execute($params);
        $total = (int) $count->fetchColumn();

        $statement = $this->db->prepare(
            'SELECT p.id, p.name, p.description, p.category_id, c.name AS category_name,'
            . ' p.price, p.quantity, p.avatar' . $from . $where
            . ' ORDER BY p.id DESC LIMIT :limit OFFSET :offset'
        );
        foreach ($params as $key => $value) {
            $statement->bindValue(':' . $key, $value, is_int($value) ? PDO::PARAM_INT : PDO::PARAM_STR);
        }
        $statement->bindValue(':limit', $pagination['per_page'], PDO::PARAM_INT);
        $statement->bindValue(':offset', $pagination['offset'], PDO::PARAM_INT);
        $statement->execute();

        $items = $statement->fetchAll();
        foreach ($items as &$item) {
            foreach (['id', 'category_id', 'price', 'quantity'] as $field) {
                $item[$field] = (int) $item[$field];
            }
        }
        unset($item);

        return [
            'items' => $items,
            'pagination' => [
                'page' => $pagination['page'],
                'per_page' => $pagination['per_page'],
                'total' => $total,
                'total_pages' => max(1, (int) ceil($total / $pagination['per_page'])),
            ],
            'categories' => $this->visibleCategories(),
        ];
    }

    private function visibleCategories(): array
    {
        $statement = $this->db->query(
            'SELECT id, name FROM categories WHERE visible_flag = 1 ORDER BY sort_order ASC, id ASC'
        );
        $categories = $statement->fetchAll();
        foreach ($categories as &$category) {
            $category['id'] = (int) $category['id'];
        }
        unset($category);
        return $categories;
    }
}
