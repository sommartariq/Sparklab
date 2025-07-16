const express = require('express');
const {
  createrole,
  getallrole,
  getrolebyid,
  updaterole,
  deleterole,
  updateRolePermissions,
  getRolePermissions
} = require('../controllers/rolecontroller');

const router = express.Router();

router.post('/create', createrole);
router.get('/get', getallrole);
router.get('/get/:id', getrolebyid);
router.put('/edit/:id', updaterole);
router.delete('/delete/:id', deleterole);
router.put('/permissions/:id', updateRolePermissions);
router.get('/permissions/:id', getRolePermissions);

module.exports = router;
