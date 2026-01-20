const successResponse = (res, data, message = 'تمت العملية بنجاح', statusCode = 200) => {
  return res.status(statusCode).json({
    success: true,
    message,
    data,
  });
};

const createdResponse = (res, data, message = 'تم الإنشاء بنجاح') => {
  return successResponse(res, data, message, 201);
};

const paginatedResponse = (res, { items, total, page, limit, totalPages }, message = 'تم جلب البيانات بنجاح') => {
  return res.status(200).json({
    success: true,
    message,
    data: items,
    pagination: {
      total,
      page,
      limit,
      totalPages,
    },
  });
};

const noContentResponse = (res) => {
  return res.status(204).send();
};

module.exports = {
  successResponse,
  createdResponse,
  paginatedResponse,
  noContentResponse,
};
