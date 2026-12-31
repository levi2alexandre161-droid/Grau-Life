"""Run with python3 -m unittest discover -s tests -p rounds.py"""
import unittest
from server.ride import Round, valid


class RoundTests(unittest.TestCase):
    def setUp(self):
        self.room = Round(0)
        self.state = [20, 150, 0, 50, 6, 3, 2, 30, 1, 1, 2, 3, 4, 5]

    def test_land(self):
        self.room.update(1, self.state, 3)
        self.state[3] = 0
        self.room.update(1, self.state, 7)
        self.assertEqual(self.room.scores[1], 4)
        self.room.update(1, self.state, 91)
        self.assertEqual(self.room.previous, [1,4])
        self.assertEqual(self.room.scores[1], 0)

    def test_crash(self):
        self.room.update(2, self.state, 2)
        self.state[8] = 0
        self.room.update(2, self.state, 4)
        self.assertEqual(self.room.scores[2], 0)
        self.assertNotIn(2, self.room.starts)

    def test_bounds(self):
        self.assertTrue(valid(self.state))
        self.state[10] = 7
        self.assertFalse(valid(self.state))
