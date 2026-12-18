import { defineReader } from 'catweb';
import { posts } from './posts';

export default defineReader({ list: posts });
