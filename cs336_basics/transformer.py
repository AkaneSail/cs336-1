import torch
from torch import nn
from .MHA import MultiHeadAttention, softmax
from .RMSNorm import RMSNorm
from .SwiGLU import SwiGLU
from .linear import Linear
from .embedding import Embedding
class TransformBlock(nn.Module):
    def __init__(self, d_model: int, num_heads: int,
                 d_ff: int,
                 context_length: int,
                 theta: float,
                 device = None, dtype = None,
                 use_rms_norm: bool = True,
                 norm_mode: str = "pre",
                 ffn_mode: str = "swiglu"):
        super().__init__()
        self.norm_mode = norm_mode
        self.ffn_mode = ffn_mode

        # 初始化 mha
        self.mha = MultiHeadAttention(d_model, num_heads, False,context_length, theta, device, dtype)

        # 传入 RMSNorm
        if use_rms_norm:
            self.ln1 = RMSNorm(d_model ,device = device, dtype = dtype)
            self.ln2 = RMSNorm(d_model, device = device, dtype = dtype)
        else:
            self.ln1 = nn.Identity()
            self.ln2 = nn.Identity()

        # 初始化 ffn
        if ffn_mode == "swiglu":
            self.ffn = SwiGLU(d_model, d_ff, device, dtype)
        elif ffn_mode == "silu":
            d_ff = 4 * d_model
            self.ffn = nn.Sequential(
                Linear(d_model, d_ff, device, dtype),
                nn.SiLU(),
                Linear(d_ff, d_model, device, dtype),
            )
        else:
            raise ValueError("ffn_mode must be either swiglu or silu")

    def forward(self, x: torch.Tensor, token_positions: torch.Tensor = None) -> torch.Tensor:
        # 𝑦 = 𝑥 + MultiHeadSelfAttention(RMSNorm(𝑥)).
        if self.norm_mode == "pre":
            x = x + self.mha(self.ln1(x), token_positions)
            x = x + self.ffn(self.ln2(x))
        # 原版 transformer
        elif self.norm_mode == "post":
            x = self.ln1(x + self.mha(x, token_positions))
            x = self.ln2(x + self.ffn(x))

        return x


class TransformerLM(nn.Module):
    def __init__(self, vocab_size: int,
                 context_length: int,
                 d_model: int,
                 num_layers: int,
                 num_heads: int,
                 d_ff: int,
                 rope_theta: float,
                 device = None,
                 dtype = None,
                 use_rms_norm: bool = True, 
                 norm_mode: str = "pre",
                 ffn_mode: str = "swiglu"):
        super().__init__()

        self.context_length = context_length
        self.d_model = d_model
        self.num_layers = num_layers
        self.num_heads = num_heads

        self.embedding = Embedding(vocab_size, d_model, device, dtype)

        # 构建多层 transformer
        self.layers = nn.ModuleList([
            TransformBlock(d_model,
                           num_heads,
                           d_ff,
                           context_length,
                           rope_theta,
                           device = device,
                           dtype = dtype,
                           use_rms_norm = use_rms_norm,
                           norm_mode = norm_mode,
                           ffn_mode = ffn_mode)
            for _ in range(num_layers)
        ])

        if use_rms_norm:
            self.ln_final = RMSNorm(d_model, device = device, dtype = dtype)
        else:
            self.ln_final = nn.Identity()
        # 最后一层线性变化输出词表
        self.final = Linear(d_model, vocab_size, device = device, dtype = dtype)

    def forward(self, token_ids: torch.Tensor) -> torch.Tensor:

        batch_size = token_ids.shape[0]
        seq_len = token_ids.shape[1]

        token_positions = torch.arange(seq_len, device=token_ids.device).unsqueeze(0).expand(batch_size, seq_len)

        x = self.embedding(token_ids)

        for layer in self.layers:
            x = layer(x, token_positions = token_positions)

        x = self.ln_final(x)
        return self.final(x)


    @torch.no_grad()
    def generate(
        self,
        prompt_ids: torch.Tensor,
        max_new_tokens: int,
        eos_token_id: int | None = None,
        temperature: float = 1.0,
        top_p: float = 1.0,
    ) -> torch.Tensor:
        """
        从模型生成文本 ID 序列。
        
        参数:
            prompt_ids: 提示词 ID (Batch, Seq_len)
            max_new_tokens: 最多生成的词数
            eos_token_id: 停止生成的 Token ID (如 <|endoftext|>)
            temperature: 温度系数 (越高越随机，越低越确定)
            top_p: 核采样阈值
        """
        if prompt_ids.ndim != 2:
            raise ValueError("prompt_ids 必须是二维张量 (batch, seq_len)")
        if prompt_ids.shape[1] == 0:
            raise ValueError("prompt_ids 不能为空")
        if max_new_tokens < 0:
            raise ValueError("max_new_tokens 不能为负数")
        if temperature < 0:
            raise ValueError("temperature 不能为负数")
        if not 0.0 < top_p <= 1.0:
            raise ValueError("top_p 必须在 (0, 1] 范围内")

        # 设置为评估模式
        self.eval()
        
        # 将输入拷贝一份，避免修改原始数据
        generated = prompt_ids.clone()
        finished = torch.zeros(generated.shape[0], dtype=torch.bool, device=generated.device)
        
        for _ in range(max_new_tokens):
            # 裁剪输入：模型只能处理 context_length 长度的内容
            # 如果生成的序列过长，只取最后的 context_length 个词
            idx_cond = generated[:, -self.context_length:]
            
            # 前向传播得到 Logits
            # 我们只关心最后一个时间步的预测
            logits = self.forward(idx_cond) # (Batch, T, Vocab)
            logits = logits[:, -1, :]      # (Batch, Vocab)
            
            if temperature == 0:
                next_token = logits.argmax(dim=-1, keepdim=True)
            else:
                # 应用温度 (Temperature)
                if temperature != 1.0:
                    logits = logits / temperature
                
                # 应用 Top-P (Nucleus Sampling) 过滤
                if top_p < 1.0:
                    logits = self._top_p_filter(logits, top_p)
                
                # 归一化并采样
                probs = softmax(logits, dim=-1)
                next_token = torch.multinomial(probs, num_samples=1) # (Batch, 1)

            # 已结束的序列保持输出 EOS，直到整个 batch 都结束
            if eos_token_id is not None and finished.any():
                next_token = next_token.masked_fill(finished.unsqueeze(1), eos_token_id)
            
            # 拼接新词
            generated = torch.cat((generated, next_token), dim=1)
            
            # 如果遇到了 EOS，提前结束生成
            if eos_token_id is not None:
                finished |= next_token.squeeze(1) == eos_token_id
                if finished.all():
                    break
                
        return generated

    def _top_p_filter(self, logits: torch.Tensor, p: float) -> torch.Tensor:
        """内部工具函数：执行 Top-P 截断"""
        # 对词表分值进行降序排序
        sorted_logits, sorted_indices = torch.sort(logits, descending=True, dim=-1)
        
        # 计算累积概率分布
        cumulative_probs = torch.cumsum(softmax(sorted_logits, dim=-1), dim=-1)
        
        # 创建掩码：我们要去掉累积概率超过 p 的 Token
        # 逻辑：保留最小的集合 V(p)，使其概率之和 >= p
        # 我们把所有超过 p 的位置标记为 True（需要移除）
        sorted_indices_to_remove = cumulative_probs > p
        
        # 关键修正：确保至少保留第一个词（最高概率词），
        # 并且我们要保留第一个“使概率超过 p”的那个词。
        # 做法是把标记位向右移动一格。
        sorted_indices_to_remove[..., 1:] = sorted_indices_to_remove[..., :-1].clone()
        sorted_indices_to_remove[..., 0] = False
        
        # 将被移除的 Token 分数设为负无穷
        # 这里需要利用 scatter 将排序后的掩码映射回原始词表索引位置
        indices_to_remove = sorted_indices_to_remove.scatter(1, sorted_indices, sorted_indices_to_remove)
        logits = logits.masked_fill(indices_to_remove, float('-inf'))
        
        return logits
