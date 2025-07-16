const express = require('express');
const {
  createlocation,
  getalllocation,
  getlocationbyid,
  updatelocation,
  deletelocation,
} = require('../controllers/locationcontroller');

const router = express.Router();

router.post('/create', createlocation);
router.get('/get', getalllocation);
router.get('/get/:id', getlocationbyid);
router.put('/edit/:id', updatelocation);
router.delete('/delete/:id', deletelocation);

module.exports = router;
