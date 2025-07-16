const express = require('express');
const {
  createfueltype,
  getallfueltype,
  getfueltypebyid,
  updatefueltype,
  deletefueltype,
} = require('../controllers/fueltypecontroller');

const router = express.Router();

router.post('/create', createfueltype);
router.get('/get', getallfueltype);
router.get('/get/:id', getfueltypebyid);
router.put('/edit/:id', updatefueltype);
router.delete('/delete/:id', deletefueltype);

module.exports = router;
