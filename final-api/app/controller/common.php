<?php
declare(strict_types=1);

function positive_integer(mixed $value, string $field): int
{
    if ((!is_int($value) && !is_string($value))
        || filter_var($value, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]) === false) {
        throw new ApiException(422, 'Dữ liệu không hợp lệ.', [$field => 'Phải là số nguyên dương.']);
    }
    return (int) $value;
}

function pagination_params(array $query): array
{
    $page = positive_integer($query['page'] ?? 1, 'page');
    $perPage = positive_integer($query['per_page'] ?? 5, 'per_page');
    if ($perPage > 100 || $page > 1000000) {
        throw new ApiException(422, 'Tham số phân trang vượt giới hạn cho phép.', [
            'pagination' => 'page tối đa 1000000; per_page tối đa 100.',
        ]);
    }
    return ['page' => $page, 'per_page' => $perPage, 'offset' => ($page - 1) * $perPage];
}

/**
 * No6 pagination rule: default 10 rows/page, user can select 10 or 20 rows/page.
 */
function pagination_params_10_20(array $query): array
{
    $page = positive_integer($query['page'] ?? 1, 'page');
    $rawPerPage = $query['per_page'] ?? 10;
    $perPage = positive_integer($rawPerPage, 'per_page');

    if (!in_array($perPage, [10, 20], true)) {
        throw new ApiException(422, 'Số dòng mỗi trang không hợp lệ.', [
            'per_page' => 'Chỉ hỗ trợ 10 hoặc 20 dòng mỗi trang.',
        ]);
    }
    if ($page > 1000000) {
        throw new ApiException(422, 'Số trang vượt giới hạn cho phép.', [
            'page' => 'Số trang tối đa là 1000000.',
        ]);
    }

    return ['page' => $page, 'per_page' => $perPage, 'offset' => ($page - 1) * $perPage];
}

function search_keyword(array $query): string
{
    $value = $query['q'] ?? '';
    if (!is_string($value) || !mb_check_encoding($value, 'UTF-8') || mb_strlen($value, 'UTF-8') > 100) {
        throw new ApiException(422, 'Từ khóa tìm kiếm không hợp lệ.', ['q' => 'Từ khóa phải là chuỗi UTF-8 hợp lệ, tối đa 100 ký tự.']);
    }
    return trim($value);
}

/**
 * Escape LIKE wildcards so % and _ in search input match literal characters.
 */
function escape_like(string $keyword): string
{
    return '%' . str_replace(['!', '%', '_'], ['!!', '!%', '!_'], $keyword) . '%';
}

function validate_announcement(array $input): array
{
    $errors = [];
    $values = [];
    $rules = ['title' => ['Title', 150], 'content' => ['Content', 5000]];

    foreach ($rules as $field => [$label, $maxLength]) {
        $value = $input[$field] ?? '';
        if (!is_string($value)) {
            $errors[$field] = $label . ' must be a string.';
            continue;
        }
        $value = trim($value);
        if ($value === '') {
            $errors[$field] = 'Please enter the ' . mb_strtolower($label, 'UTF-8') . '.';
        } elseif (mb_strlen($value, 'UTF-8') > $maxLength) {
            $errors[$field] = $label . ' must not exceed ' . $maxLength . ' characters.';
        }
        $values[$field] = $value;
    }

    if ($errors !== []) {
        throw new ApiException(422, 'Please check your input.', $errors);
    }
    return $values;
}
